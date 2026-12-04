require_relative "errors"

module InputParser
  def self.parse_coordinates(text)
    cleaned = text.to_s.strip.upcase
    match = cleaned.match(/\A([A-J])\s*(10|[1-9])\z/)

    unless match
      raise InvalidCoordinateError,
            "Invalid format: '#{text}'. Use a letter A-J and a number 1-10 (e.g. B5)."
    end

    letter, number = match.captures
    col = letter.ord - "A".ord
    row = number.to_i - 1
    [row, col]
  end
end