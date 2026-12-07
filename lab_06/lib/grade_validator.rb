module GradeValidator
  module_function

  def numeric?(input)
    input.match?(/\A\d+\z/)
  end

  def in_range?(grade)
    (0..MAX_GRADE).cover?(grade)
  end

  def valid_grade?(input)
    numeric?(input) && in_range?(input.to_i)
  end
end