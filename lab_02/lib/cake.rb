RAISIN_CHARS = ["o", "O", "о", "О"].freeze

class Cake
  attr_reader :rows, :cols, :raisins

  def initialize(lines)
    @rows = lines.map { |line| line.strip.delete(" \t") }
    @rows = @rows.reject(&:empty?)
    raise ArgumentError, "the cake is empty" if @rows.empty?

    @cols = @rows.first.length
    validate_row_widths!

    @raisins = []
    collect_raisins!
  end

  def raisin_count
    raisins.length
  end

  def area
    rows.length * cols
  end

  private

  def validate_row_widths!
    @rows.each_with_index do |row, index|
      next if row.length == @cols

      raise ArgumentError,
            "row #{index + 1} has width #{row.length}, expected #{@cols}"
    end
  end

  def collect_raisins!
    @rows.each_with_index do |row, r|
      row.each_char.with_index do |char, c|
        if char == "."
          next
        elsif RAISIN_CHARS.include?(char)
          @raisins << [r, c]
        else
          raise ArgumentError,
                "unexpected character #{char.inspect} " \
                "(row #{r + 1}, column #{c + 1})"
        end
      end
    end
  end
end