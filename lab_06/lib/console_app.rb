class ConsoleApp
  def initialize(records, storage, report_path)
    @records = records
    @storage = storage
    @analytics = Analytics.new(records)
    @report_path = report_path
  end

  def run
    loop do
      print_menu
      choice = $stdin.gets&.strip.to_s
      case choice
      when '1' then show_records
      when '2' then show_student_averages
      when '3' then show_extremes
      when '4' then show_subject_averages
      when '5' then search_student
      when '6' then add_record
      when '7' then edit_record
      when '8' then delete_record
      when '9' then build_report
      when '0'
        puts 'Goodbye!'
        break
      else
        puts "Error: unknown option '#{choice}'."
      end
    end
  rescue Interrupt
    puts "\nInterrupted. Goodbye!"
  end

  private

  def print_menu
    puts
    puts '=== Student Grade Analyzer ==='
    puts ' 1. Show all records'
    puts ' 2. Average grade per student'
    puts ' 3. Highest / lowest average student'
    puts ' 4. Average grade per subject'
    puts ' 5. Search student by name'
    puts ' 6. Add a grade'
    puts ' 7. Edit a grade'
    puts ' 8. Delete a grade'
    puts ' 9. Generate report (report.txt)'
    puts ' 0. Exit'
    print 'Choose an option: '
  end

  def show_records
    if @records.empty?
      puts 'No student records available.'
      return
    end

    puts format('%-15s %-15s %s', 'NAME', 'SUBJECT', 'GRADE')
    puts '-' * 35
    @records.each { |r| puts format('%-15s %-15s %d', r.name, r.subject, r.grade) }
  end

  def show_student_averages
    if @records.empty?
      puts 'No student records available.'
      return
    end

    puts 'Average grade per student:'
    @analytics.averages_by_student.each do |name, avg|
      puts format('  %-15s %.2f', name, avg)
    end
  end

  def show_extremes
    if @records.empty?
      puts 'No student records available.'
      return
    end

    top = @analytics.best
    bottom = @analytics.worst
    puts format('Highest average: %s (%.2f)', top[0], top[1])
    puts format('Lowest average:  %s (%.2f)', bottom[0], bottom[1])
  end

  def show_subject_averages
    if @records.empty?
      puts 'No student records available.'
      return
    end

    puts 'Average grade per subject:'
    @analytics.averages_by_subject.each do |subject, avg|
      puts format('  %-15s %.2f', subject, avg)
    end
  end

  def search_student
    print 'Enter student name: '
    name = $stdin.gets&.strip.to_s
    found = @analytics.find_by_name(name)
    if found.empty?
      puts "Student '#{name}' not found."
    else
      puts "Records for #{found.first.name}:"
      found.each { |r| puts format('  %-15s %d', r.subject, r.grade) }
      printf("  Average: %.2f\n", @analytics.average_for_student(found.first.name))
    end
  end

  def add_record
    print 'Name: '
    name = $stdin.gets&.to_s&.strip.to_s
    print 'Subject: '
    subject = $stdin.gets&.to_s&.strip.to_s
    print 'Grade (0-100): '
    grade_input = $stdin.gets&.to_s&.strip.to_s

    if name.empty? || subject.empty?
      puts 'Error: name and subject must not be empty.'
      return
    end

    unless GradeValidator.numeric?(grade_input)
      puts "Error: '#{grade_input}' is not a valid grade."
      return
    end

    grade = grade_input.to_i
    unless GradeValidator.in_range?(grade)
      puts "Error: grade must be between 0 and #{MAX_GRADE}."
      return
    end

    @records << Record.new(name, subject, grade)
    @storage.save_records(@records)
    puts "Added: #{name}, #{subject}, #{grade}."
  end

  def edit_record
    show_records
    return if @records.empty?

    print 'Index of the record to edit (1-based): '
    index = $stdin.gets&.to_i
    if index.nil? || index < 1 || index > @records.size
      puts 'Error: invalid index.'
      return
    end

    record = @records[index - 1]
    print "Subject (#{record.subject}): "
    subject = $stdin.gets&.to_s&.strip.to_s
    record.subject = subject unless subject.empty?
    print "Grade (#{record.grade}): "
    grade_input = $stdin.gets&.to_s&.strip.to_s
    if grade_input.empty?
      puts 'Grade unchanged.'
    elsif GradeValidator.valid_grade?(grade_input)
      record.grade = grade_input.to_i
    else
      puts "Error: '#{grade_input}' is not a valid grade; keeping #{record.grade}."
    end

    @storage.save_records(@records)
    puts 'Record updated.'
  end

  def delete_record
    show_records
    return if @records.empty?

    print 'Index of the record to delete (1-based): '
    index = $stdin.gets&.to_i
    if index.nil? || index < 1 || index > @records.size
      puts 'Error: invalid index.'
      return
    end

    removed = @records.delete_at(index - 1)
    @storage.save_records(@records)
    puts "Deleted: #{removed.name}, #{removed.subject}, #{removed.grade}."
  end

  def build_report
    lines = []
    lines << 'Student Performance Report'
    lines << "Generated at: #{Time.now.strftime('%Y-%m-%d %H:%M:%S')}"
    lines << ''
    lines << "Total records: #{@records.size}"
    lines << ''

    lines << 'Average grade per student:'
    if @analytics.averages_by_student.empty?
      lines << '  No data.'
    else
      @analytics.averages_by_student.each do |name, avg|
        lines << format('  %-15s %.2f', name, avg)
      end
    end
    lines << ''

    lines << 'Average grade per subject:'
    if @analytics.averages_by_subject.empty?
      lines << '  No data.'
    else
      @analytics.averages_by_subject.each do |subject, avg|
        lines << format('  %-15s %.2f', subject, avg)
      end
    end
    lines << ''

    if @records.empty?
      lines << 'Highest average: n/a'
      lines << 'Lowest average: n/a'
    else
      top = @analytics.best
      bottom = @analytics.worst
      lines << format('Highest average: %s (%.2f)', top[0], top[1])
      lines << format('Lowest average:  %s (%.2f)', bottom[0], bottom[1])
    end

    File.write(@report_path, lines.join("\n") + "\n")
    puts "Report saved to #{@report_path}."
  end
end