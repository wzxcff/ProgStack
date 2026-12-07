require_relative 'expense_validation'
require_relative 'expense_store'
require_relative 'expense_report'

class ExpenseTracker
  CATEGORIES = ExpenseValidation::CATEGORIES
  MAX_DESCRIPTION = ExpenseValidation::MAX_DESCRIPTION

  def initialize(file_path, store: ExpenseStore.new)
    @file_path = file_path
    @store = store
    @expenses = []
    @next_id = 1
    @dirty = false
  end

  def load!
    loaded = @store.load(@file_path)
    return false unless loaded

    @expenses, @next_id = loaded
    true
  end

  def save!
    result = @store.save(@file_path, @expenses)
    @dirty = false if result
    result
  end

  def dirty?
    @dirty
  end

  def expenses
    @expenses
  end

  def add_expense(input)
    date_str, amount_str, category, *desc_parts = input.split(/\s*,\s*/)
    description = desc_parts.join(',').to_s.strip

    date = ExpenseValidation.parse_date(date_str.to_s.strip)
    return puts('ERROR: Date must be a real calendar date in YYYY-MM-DD format.') && false unless date

    amount = ExpenseValidation.parse_kopecks(amount_str.to_s.strip)
    return puts('ERROR: Amount must be a positive integer number of kopecks (e.g. 12550).') && false unless amount

    unless CATEGORIES.include?(category.to_s.strip.downcase)
      puts "ERROR: Category must be one of: #{CATEGORIES.join(', ')}."
      return false
    end

    if description.empty?
      puts 'ERROR: Description must not be empty.'
      return false
    end
    if description.length > MAX_DESCRIPTION
      puts "ERROR: Description must be at most #{MAX_DESCRIPTION} characters."
      return false
    end

    expense = {
      'id' => @next_id,
      'date' => date.to_s,
      'amount_in_kopecks' => amount,
      'category' => category.strip.downcase,
      'description' => description
    }
    @expenses << expense
    @next_id += 1
    @dirty = true
    puts "Expense added with id #{expense['id']}."
    true
  end

  def import_expenses(file_path)
    unless File.exist?(file_path)
      puts "ERROR: Import file '#{file_path}' not found."
      return false
    end

    raw = File.read(file_path)
    data = begin
      JSON.parse(raw)
    rescue JSON::ParserError => e
      puts "ERROR: Import file is corrupted (#{e.message})."
      return false
    end

    unless data.is_a?(Array)
      puts 'ERROR: Import file must contain a JSON array of expenses.'
      return false
    end

    imported = 0
    skipped = 0
    data.each_with_index do |item, i|
      if ExpenseValidation.valid_record?(item)
        rec = item.transform_keys(&:to_s)
        rec['id'] = @next_id
        @next_id += 1
        @expenses << rec
        imported += 1
      else
        skipped += 1
        puts "  Skipped invalid record at index #{i}: #{item.inspect}"
      end
    end

    if imported.zero?
      puts "No valid records imported (#{skipped} skipped)."
      return false
    end

    @dirty = true
    puts "Imported #{imported} expense(s), skipped #{skipped}."
    true
  end

  def delete_expense(id)
    expense = @expenses.find { |e| e['id'] == id }
    unless expense
      puts "ERROR: No expense with id #{id}."
      return false
    end
    @expenses.delete(expense)
    @dirty = true
    puts "Expense #{id} deleted."
    true
  end

  def sorted_expenses
    ExpenseReport.new(@expenses).sorted_expenses
  end

  def show_all
    ExpenseReport.new(@expenses).show_all
  end

  def filter(category, date_from, date_to)
    from = ExpenseValidation.parse_date(date_from.to_s.strip)
    unless from
      puts 'ERROR: Start date must be a real date in YYYY-MM-DD format.'
      return
    end
    to = ExpenseValidation.parse_date(date_to.to_s.strip)
    unless to
      puts 'ERROR: End date must be a real date in YYYY-MM-DD format.'
      return
    end
    if from > to
      puts 'ERROR: Start date cannot be later than end date.'
      return
    end

    cat = category.to_s.strip.downcase
    unless cat.empty? || CATEGORIES.include?(cat)
      puts "ERROR: Category must be one of: #{CATEGORIES.join(', ')} (or empty for all)."
      return
    end

    result = sorted_expenses.select do |e|
      (cat.empty? || e['category'] == cat) &&
        e['date'] >= from.to_s && e['date'] <= to.to_s
    end
    ExpenseReport.new(result).print_table(
      result, "Filtered expenses (#{cat.empty? ? 'all categories' : cat}, #{from}..#{to}):"
    )
  end

  def show_stats
    ExpenseReport.new(@expenses).show_stats
  end

  def period_stats(date_from, date_to)
    from = ExpenseValidation.parse_date(date_from.to_s.strip)
    unless from
      puts 'ERROR: Start date must be a real date in YYYY-MM-DD format.'
      return
    end
    to = ExpenseValidation.parse_date(date_to.to_s.strip)
    unless to
      puts 'ERROR: End date must be a real date in YYYY-MM-DD format.'
      return
    end
    if from > to
      puts 'ERROR: Start date cannot be later than end date.'
      return
    end

    in_period = sorted_expenses.select { |e| e['date'] >= from.to_s && e['date'] <= to.to_s }
    sum = in_period.sum { |e| e['amount_in_kopecks'] }
    puts "Period #{from}..#{to}: #{in_period.size} expense(s), total #{ExpenseValidation.kopecks_to_hryvnias(sum)} UAH."
    ExpenseReport.new(in_period).print_table(in_period, 'Expenses in period:')
  end
end