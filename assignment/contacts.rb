# frozen_string_literal: true

require "csv"
require "json"
require "fileutils"

input_path  = File.join(__dir__, "data", "contacts.csv")
output_dir  = File.join(__dir__, "output")
json_path   = File.join(output_dir, "contacts.json")
errors_path = File.join(output_dir, "errors.csv")

unless File.exist?(input_path)
  warn "Error: File #{input_path} not found."
  exit 1
end

EMAIL_REGEX = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/

valid_contacts = []
errors = []

CSV.foreach(input_path, headers: true, encoding: "UTF-8").with_index(1) do |row, row_num|
  name  = row["name"].to_s.strip
  email = row["email"].to_s.strip

  reasons = []
  reasons << "empty name" if name.empty?
  reasons << "wrong email" unless email.match?(EMAIL_REGEX)

  if reasons.empty?
    valid_contacts << {
      "name"  => name,
      "email" => email.downcase
    }
  else
    errors << [row_num, reasons.join("; ")]
  end
end

FileUtils.mkdir_p(output_dir)

File.write(json_path, JSON.pretty_generate(valid_contacts) + "\n", encoding: "UTF-8")

CSV.open(errors_path, "w", encoding: "UTF-8") do |csv|
  csv << ["row", "reason"]
  errors.each { |err| csv << err }
end

puts "Correct: #{valid_contacts.size}, with errors: #{errors.size}"