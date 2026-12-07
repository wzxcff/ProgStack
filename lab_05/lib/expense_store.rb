require 'json'
require_relative 'expense_validation'

class ExpenseStore
  def load(file_path)
    unless File.exist?(file_path)
      puts 'Data file not found. Starting with an empty expense list.'
      return [[], 1]
    end

    raw = File.read(file_path)
    if raw.strip.empty?
      puts "ERROR: Data file '#{file_path}' is empty. Fix it and try again."
      return nil
    end

    data = begin
      JSON.parse(raw)
    rescue JSON::ParserError => e
      puts "ERROR: Data file '#{file_path}' is corrupted (#{e.message}). Aborting."
      return nil
    end

    unless data.is_a?(Array)
      puts 'ERROR: Data file must contain a JSON array of expenses. Aborting.'
      return nil
    end

    data.each_with_index do |item, i|
      unless ExpenseValidation.valid_record?(item)
        puts "ERROR: Invalid expense record at index #{i} in '#{file_path}'. Aborting."
        return nil
      end
    end

    expenses = data.map { |h| h.transform_keys(&:to_s) }
    next_id = expenses.map { |e| e['id'] }.max.to_i + 1
    puts "Loaded #{expenses.size} expense(s) from #{file_path}."
    [expenses, next_id]
  end

  def save(file_path, expenses)
    File.write(file_path, JSON.pretty_generate(expenses.map { |e| string_keys(e) }))
    true
  rescue StandardError => e
    puts "ERROR: Saving failed (#{e.message}). Changes are NOT saved."
    false
  end

  private

  def string_keys(expense)
    {
      'id' => expense['id'],
      'date' => expense['date'],
      'amount_in_kopecks' => expense['amount_in_kopecks'],
      'category' => expense['category'],
      'description' => expense['description']
    }
  end
end