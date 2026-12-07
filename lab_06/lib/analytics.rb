class Analytics
  def initialize(records)
    @records = records
  end

  def student_names
    @records.map(&:name).uniq
  end

  def subjects
    @records.map(&:subject).uniq
  end

  def average_for_student(name)
    grades = @records.select { |r| r.name.casecmp?(name) }.map(&:grade)
    grades.empty? ? 0.0 : grades.sum.fdiv(grades.size)
  end

  def average_for_subject(subject)
    grades = @records.select { |r| r.subject.casecmp?(subject) }.map(&:grade)
    grades.empty? ? 0.0 : grades.sum.fdiv(grades.size)
  end

  def find_by_name(name)
    @records.select { |r| r.name.casecmp?(name) }
  end

  def averages_by_student
    student_names.map { |n| [n, average_for_student(n)] }
  end

  def averages_by_subject
    subjects.map { |s| [s, average_for_subject(s)] }
  end

  def best
    averages_by_student.max_by { |_name, avg| avg }
  end

  def worst
    averages_by_student.min_by { |_name, avg| avg }
  end
end