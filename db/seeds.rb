puts "Seeding database..."

# ── Branches ──────────────────────────────────────────────
branches = [
  { name: "Honeysuckle Accra Central", address: "High Street, Accra Central, Accra", phone: "+233200000001" },
  { name: "Honeysuckle Osu",           address: "Oxford Street, Osu, Accra",          phone: "+233200000002" },
  { name: "Honeysuckle East Legon",    address: "American House, East Legon, Accra",   phone: "+233200000003" },
  { name: "Honeysuckle Tema",          address: "Community 1, Tema, Greater Accra",    phone: "+233200000004" },
  { name: "Honeysuckle Airport",       address: "Airport Residential, Accra",          phone: "+233200000005" }
]

branches.each do |b|
  Branch.find_or_create_by(name: b[:name]) do |branch|
    branch.address  = b[:address]
    branch.phone    = b[:phone]
    branch.is_active = true
  end
end
puts "✓ #{Branch.count} branches created"

# ── Super Admin ───────────────────────────────────────────
admin = User.find_or_initialize_by(email: "admin@honeysuckle.com")
if admin.new_record?
  admin.assign_attributes(
    first_name:     "Super",
    last_name:      "Admin",
    phone:          "+233200000000",
    password:       "Honeysuckle@2026!",
    role:           :super_admin,
    is_active:      true,
    phone_verified: true,
    email_verified: true
  )
  admin.save!
  puts "✓ Super admin created — email: admin@honeysuckle.com / password: Honeysuckle@2026!"
else
  puts "✓ Super admin already exists"
end

# ── Default Rewards ───────────────────────────────────────
rewards = [
  { name: "Free Soft Drink",       description: "Any soft drink or mocktail",         points_required: 50,  reward_type: :drink,   stock_limit: nil },
  { name: "Free Side Dish",        description: "Any side dish or local beer",         points_required: 100, reward_type: :food,    stock_limit: nil },
  { name: "Free Classic Wings",    description: "Classic wings portion (6 pieces)",    points_required: 200, reward_type: :food,    stock_limit: nil },
  { name: "10% Discount Voucher",  description: "10% off your total bill",             points_required: 150, reward_type: :discount, stock_limit: nil },
  { name: "Free Draught Beer",     description: "One draught beer of your choice",     points_required: 120, reward_type: :drink,   stock_limit: nil }
]

rewards.each do |r|
  Reward.find_or_create_by(name: r[:name]) do |reward|
    reward.description     = r[:description]
    reward.points_required = r[:points_required]
    reward.reward_type     = r[:reward_type]
    reward.stock_limit     = r[:stock_limit]
    reward.is_active       = true
  end
end
puts "✓ #{Reward.count} rewards created"

puts "\n✅ Seeding complete!"
puts "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
puts "Super Admin Email:    admin@honeysuckle.com"
puts "Super Admin Password: Honeysuckle@2026!"
puts "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"