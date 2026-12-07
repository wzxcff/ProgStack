require_relative 'lib/expense_tracker'
require_relative 'lib/expense_menu'

DATA_FILE = File.join(__dir__, 'data', 'expenses.json')

tracker = ExpenseTracker.new(DATA_FILE)
if tracker.load!
  ExpenseMenu.new(tracker).run
end