require_relative 'constants'

class MoveReader
  PROMPT = 'Enter row, column and number (1-4), or q to quit: '.freeze

  def read
    print PROMPT
    input = gets
    return [:eof, nil] if input.nil?

    input = input.strip
    return :quit if input.casecmp('q').zero?

    parts = input.split
    unless parts.length == 3 && parts.all? { |p| p.match?(/\A\d+\z/) }
      return [:invalid, "Invalid input '#{input}'. Use three numbers: row col number (or q)."]
    end

    row, col, number = parts.map(&:to_i)
    unless (1..SIZE).cover?(row) && (1..SIZE).cover?(col)
      return [:invalid, 'Row and column must be between 1 and 4.']
    end
    unless (1..SIZE).cover?(number)
      return [:invalid, 'Number must be between 1 and 4.']
    end

    [:move, row - 1, col - 1, number]
  end
end