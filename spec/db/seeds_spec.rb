require "rails_helper"

RSpec.describe "db/seeds.rb" do
  it "creates the demo accounts with their roles (regression: roles were silently dropped)" do
    expect {
      quietly { Rails.application.load_seed }
    }.to change(User, :count).by(7)

    expect(User.find_by!(email: "admin@shopfloor.local")).to be_admin
    expect(User.find_by!(email: "scheduler@shopfloor.local")).to be_scheduler
    expect(User.find_by!(email: "viewer@shopfloor.local")).to be_viewer
    expect(User.where(role: nil)).to be_empty
  end

  it "is idempotent" do
    quietly { Rails.application.load_seed }
    expect { quietly { Rails.application.load_seed } }.not_to change(User, :count)
  end

  context "in production" do
    before { allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new("production")) }

    around do |example|
      saved = ENV.to_h.slice("ADMIN_EMAIL", "ADMIN_PASSWORD")
      ENV.delete("ADMIN_EMAIL")
      ENV.delete("ADMIN_PASSWORD")
      example.run
    ensure
      ENV.delete("ADMIN_EMAIL")
      ENV.delete("ADMIN_PASSWORD")
      ENV.update(saved)
    end

    it "creates no accounts unless the first admin is configured" do
      expect { quietly { load Rails.root.join("db/seeds.rb") } }.not_to change(User, :count)
    end

    it "creates one admin from the environment, once" do
      ENV["ADMIN_EMAIL"] = "Owner@example.com"
      ENV["ADMIN_PASSWORD"] = "a-long-test-password"

      expect {
        2.times { quietly { load Rails.root.join("db/seeds.rb") } }
      }.to change(User, :count).by(1)

      admin = User.find_by!(email: "owner@example.com")
      expect(admin).to be_admin
      expect(admin.valid_password?("a-long-test-password")).to be(true)
    end
  end

  def quietly
    original = $stdout
    $stdout = StringIO.new
    yield
  ensure
    $stdout = original
  end
end
