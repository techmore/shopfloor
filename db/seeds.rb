puts "Seeding..."
if Rails.env.production?
  # The demo accounts are for local use. A new production database gets one
  # admin, and only when both variables are set.
  email = ENV["ADMIN_EMAIL"].to_s.strip.downcase
  password = ENV["ADMIN_PASSWORD"].to_s
  if email.empty? || password.empty?
    puts "Set ADMIN_EMAIL and ADMIN_PASSWORD, then run db:seed, to create the first admin."
  elsif User.exists?(email: email)
    puts "Admin already exists."
  else
    User.create!(email: email, password: password, password_confirmation: password, name: "Admin", role: :admin, active: true)
    puts "Created the first admin."
  end
else
  unless User.exists?(email: "admin@shopfloor.local")
    User.create!(email: "admin@shopfloor.local", password: "password123", password_confirmation: "password123", name: "Admin", role: :admin, department: "Management", employee_id: "ADMIN-001", active: true)
    puts "  Created admin: admin@shopfloor.local / password123"
  end
  [
    { email: "viewer@shopfloor.local",  name: "Viewer",   role: :viewer,   department: "Quality",   employee_id: "EMP-001" },
    { email: "operator@shopfloor.local", name: "Operator", role: :operator, department: "Production", employee_id: "EMP-002" },
    { email: "author@shopfloor.local",   name: "Author",   role: :author,   department: "Engineering", employee_id: "EMP-003" },
    { email: "reviewer@shopfloor.local", name: "Reviewer", role: :reviewer, department: "Quality",   employee_id: "EMP-004" },
    { email: "approver@shopfloor.local", name: "Approver", role: :approver, department: "Management", employee_id: "EMP-005" },
    { email: "scheduler@shopfloor.local", name: "Scheduler", role: :scheduler, department: "Production", employee_id: "EMP-006" }
  ].each do |u|
    unless User.exists?(email: u[:email])
      User.create!(**u, password: "password123", password_confirmation: "password123", active: true)
      puts "  Created #{u[:role]}: #{u[:email]} / password123"
    end
  end
  puts ""
  puts "All passwords: password123"
end
