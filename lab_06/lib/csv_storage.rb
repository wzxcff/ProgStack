require 'csv'
require_relative 'record'
require_relative 'grade_validator'

class CsvStorage
  def initialize(path)
    @path = path
  end

  def load_records
    records = []
    unless File.exist?(@path)
      puts "Warning: file '#{@path}' not found. Starting with an empty dataset."
      return records
    end

    rows = CSV.read(@path, headers: true)
    if rows.nil? || rows.empty?
      puts "Warning: file '#{@path}' is empty."
      return records
    end

    rows.each_with_index do |row, index|
      name = row['name']&.to_s&.strip
      subject = row['subject']&.to_s&.strip
      raw_grade = row['grade']&.to_s&.strip

      if name.nil? || name.empty? || subject.nil? || subject.empty? || raw_grade.nil? || raw_grade.empty?
        puts "Warning: skipping row #{index + 2} (missing name, subject or grade)."
        next
      end

      unless GradeValidator.numeric?(raw_grade)
        puts "Warning: skipping row #{index + 2} (grade '#{raw_grade}' is not a number)."
        next
      end

      grade = raw_grade.to_i
      unless GradeValidator.in_range?(grade)
        puts "Warning: skipping row #{index + 2} (grade #{grade} out of range 0..#{MAX_GRADE})."
        next
      end

      records << Record.new(name, subject, grade)
    end

    records
  end

  def save_records(records)
    CSV.open(@path, 'w') do |csv|
      csv << %w[name subject grade]
      records.each { |r| csv << [r.name, r.subject, r.grade] }
    end
  end
end