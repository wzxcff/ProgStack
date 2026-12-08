NAME_RULE = ->(value) {
  value.is_a?(String) && value.length.between?(3, 30)
}

AGE_RULE = ->(value) {
  value.is_a?(Integer) && value.between?(18, 100)
}

EMAIL_RULE = ->(value) {
  value.is_a?(String) &&
    !!(value =~ /\A[\w.+-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+\z/)
}

PASSWORD_RULE = ->(value) {
  value.is_a?(String) &&
    value.length >= 8 &&
    value.match?(/\d/) &&
    value.match?(/[A-Z]/)
}

MESSAGES = {
  NAME_RULE     => "Name must be a string of 3 to 30 characters",
  AGE_RULE      => "Age must be an integer from 18 to 100",
  EMAIL_RULE    => "Invalid email format",
  PASSWORD_RULE => "Password must have at least 8 characters, one digit and one uppercase letter"
}.freeze

def validate(value, rules)
  rules.each_with_object([]) do |rule, errors|
    next if rule.call(value)

    message = MESSAGES[rule] || "Invalid value"
    errors << message
  end
end

def create_min_length_validator(length)
  ->(value) { value.is_a?(String) && value.length >= length }
end

MIN_NAME = create_min_length_validator(3)

VALIDATORS = {
  name: [NAME_RULE],
  age: [AGE_RULE],
  email: [EMAIL_RULE],
  password: [PASSWORD_RULE]
}.freeze

def validate_user(user, validators)
  errors = {}
  validators.each do |field, rules|
    field_errors = validate(user[field], rules)
    errors[field] = field_errors unless field_errors.empty?
  end
  errors
end

def process_users(users)
  users.each do |user|
    yield user
  end
end

PARENT_EMAIL_CHECK = Proc.new do |user|
  next nil unless user[:age].is_a?(Integer) && user[:age] < 21

  parent = user[:parent_email]
  if parent.nil? || parent.to_s.strip.empty?
    errors_for_user = ["Parent email is required for users under 21"]
  elsif !EMAIL_RULE.call(parent)
    errors_for_user = ["Invalid parent email format"]
  else
    errors_for_user = []
  end
  errors_for_user.empty? ? nil : errors_for_user
end

users = [
  { name: "Alice", age: 25, email: "alice@example.com", password: "Secret123" },
  { name: "Bo", age: 19, email: "bo.example.com", password: "short" },
  { name: "Carol", age: 19, email: "carol@example.com", password: "Str0ngPass", parent_email: "mom@example.com" },
  { name: "Dave", age: 20, email: "dave@example.com", password: "Str0ngPass" }
]

puts "=== Validation results ==="
process_users(users) do |user|
  result = validate_user(user, VALIDATORS)

  conditional = PARENT_EMAIL_CHECK.call(user)
  result[:parent_email] = conditional if conditional

  puts "User: #{user[:name]}"
  if result.empty?
    puts "  No errors"
  else
    result.each do |field, messages|
      messages.each { |msg| puts "  #{field}: #{msg}" }
    end
  end
end

puts
puts "=== Closure validator demo (create_min_length_validator) ==="
title_validator = create_min_length_validator(10)
puts "validate('Ruby', [title_validator])      -> #{validate('Ruby', [title_validator]).inspect}"
puts "validate('Ruby Rocks!', [title_validator]) -> #{validate('Ruby Rocks!', [title_validator]).inspect}"

puts
puts "=== Multiple errors on one value (no early stop) ==="
rules = [MIN_NAME, NAME_RULE]
puts validate("Jo", rules).inspect