require_relative 'lib/record'
require_relative 'lib/grade_validator'
require_relative 'lib/csv_storage'
require_relative 'lib/analytics'
require_relative 'lib/console_app'

CSV_FILE = File.join(__dir__, 'data', 'students.csv')
REPORT_FILE = 'report.txt'

storage = CsvStorage.new(CSV_FILE)
records = storage.load_records
ConsoleApp.new(records, storage, REPORT_FILE).run