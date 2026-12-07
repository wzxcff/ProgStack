class ExpenseMenu
  def initialize(tracker)
    @tracker = tracker
  end

  def run
    loop do
      puts
      puts '=== ExpenseTracker ==='
      puts '1. Add expense'
      puts '2. View all expenses'
      puts '3. Filter by category and period'
      puts '4. Delete expense by id (with confirmation)'
      puts '5. Statistics'
      puts '6. Import expenses from JSON file'
      puts '7. Exit'
      choice = ask('Choose an action: ')

      case choice.to_s.strip
      when '1'
        add_expense
      when '2'
        @tracker.show_all
      when '3'
        filter
      when '4'
        delete_expense
      when '5'
        statistics
      when '6'
        import
      when '7'
        exit_menu
        break
      else
        puts 'ERROR: Unknown command. Enter a number from 1 to 7.'
      end
    end
  end

  private

  def add_expense
    puts 'Enter: date,amount_in_kopecks,category,description'
    puts 'Example: 2026-01-15,12550,food,Groceries'
    puts "Categories: #{ExpenseTracker::CATEGORIES.join(', ')}"
    input = ask('> ')
    @tracker.add_expense(input) if input && !input.empty?
    @tracker.save! if @tracker.dirty?
  end

  def filter
    puts 'Leave category empty to skip the category filter.'
    category = ask('Category (food/transport/study/entertainment/other): ')
    from = ask('Start date (YYYY-MM-DD): ')
    to = ask('End date (YYYY-MM-DD): ')
    @tracker.filter(category, from, to)
  end

  def delete_expense
    id_str = ask('Id of expense to delete: ')
    id = id_str.to_s.strip.match?(/\A\d+\z/) ? id_str.to_s.strip.to_i : nil
    unless id
      puts 'ERROR: Id must be a positive integer.'
      return
    end
    expense = @tracker.expenses.find { |e| e['id'] == id }
    unless expense
      puts "ERROR: No expense with id #{id}."
      return
    end
    answer = ask("Delete expense #{id} (#{expense['date']}, #{expense['description']})? [y/N]: ")
    if answer.to_s.strip.downcase == 'y'
      @tracker.delete_expense(id)
      @tracker.save! if @tracker.dirty?
    else
      puts 'Deletion cancelled.'
    end
  end

  def statistics
    @tracker.show_stats
    puts
    from = ask('Period start date for extra stats (YYYY-MM-DD) or empty to skip: ')
    if from && !from.strip.empty?
      to = ask('Period end date (YYYY-MM-DD): ')
      @tracker.period_stats(from, to)
    end
  end

  def import
    path = ask('Path to JSON file with expenses: ')
    return if path.nil? || path.strip.empty?

    if @tracker.import_expenses(path.strip)
      @tracker.save! if @tracker.dirty?
    end
  end

  def exit_menu
    if @tracker.dirty?
      if @tracker.save!
        puts 'Changes saved. Goodbye!'
      else
        puts 'WARNING: Unsaved changes remain due to a save error. Goodbye!'
      end
    else
      puts 'Goodbye!'
    end
  end

  def ask(prompt)
    print prompt
    $stdout.flush
    $stdin.gets&.chomp
  end
end