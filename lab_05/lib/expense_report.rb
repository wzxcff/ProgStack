class ExpenseReport
  def initialize(expenses)
    @expenses = expenses
  end

  def sorted_expenses
    @expenses.sort_by { |e| [e['date'], e['id']] }
  end

  def print_table(expenses, title = 'Expenses')
    puts title
    if expenses.empty?
      puts 'No expenses to show.'
      return
    end
    puts format('%-5s %-12s %12s %-14s %s', 'id', 'date', 'amount', 'category', 'description')
    puts '-' * 70
    expenses.each do |e|
      puts format('%-5d %-12s %12s %-14s %s',
                  e['id'], e['date'], ExpenseValidation.kopecks_to_hryvnias(e['amount_in_kopecks']),
                  e['category'], e['description'])
    end
  end

  def show_all
    print_table(sorted_expenses, 'All expenses:')
  end

  def show_stats
    if @expenses.empty?
      puts 'No expenses recorded yet.'
      return
    end

    total = @expenses.sum { |e| e['amount_in_kopecks'] }
    puts "Total expenses: #{ExpenseValidation.kopecks_to_hryvnias(total)} UAH (#{total} kopecks)"

    puts 'By category:'
    ExpenseValidation::CATEGORIES.each do |cat|
      sum = @expenses.select { |e| e['category'] == cat }.sum { |e| e['amount_in_kopecks'] }
      puts format('  %-14s %s UAH', cat, ExpenseValidation.kopecks_to_hryvnias(sum))
    end

    max = @expenses.map { |e| e['amount_in_kopecks'] }.max
    biggest = @expenses.select { |e| e['amount_in_kopecks'] == max }
    puts "Largest expense(s): #{biggest.size} expense(s) of #{ExpenseValidation.kopecks_to_hryvnias(max)} UAH:"
    biggest.each { |e| puts format('  id %d, %s, %s: %s', e['id'], e['date'], e['category'], e['description']) }
  end
end