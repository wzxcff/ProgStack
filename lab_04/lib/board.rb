require_relative "errors"
require_relative "ship"

class Board
  SIZE = 10
  SHIP_SIZES = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1].freeze
  WATER = "."
  SHIP_MARK = "S"
  MISS_MARK = "M"
  HIT_MARK = "X"
  SUNK_MARK = "#"

  attr_reader :ships

  def initialize
    @ships = []
    @states = Array.new(SIZE) { Array.new(SIZE) }
  end

  def place_ships!
    200.times do
      reset_field
      begin
        SHIP_SIZES.each { |size| place_one_ship(size) }
        return
      rescue GameError
        next
      end
    end
    raise GameError, "Cannot place all ships on the field"
  end

  def shoot(row, col)
    validate_coordinates!(row, col)

    if @states[row][col]
      raise AlreadyShotError, "Cell #{Board.cell_name(row, col)} has already been shot at"
    end

    ship = ship_at(row, col)
    if ship
      ship.hit!
      @states[row][col] = :hit
      return ship.sunk? ? :sunk : :hit
    else
      @states[row][col] = :miss
      return :miss
    end
  end

  def to_s(reveal_ships: false)
    header = "   " + ("A".."J").to_a.join(" ") + "\n"
    rows = (0...SIZE).map do |row|
      cells = (0...SIZE).map do |col|
        cell_symbol(row, col, reveal_ships)
      end
      "#{row + 1}".rjust(2) + " " + cells.join(" ")
    end
    header + rows.join("\n") + "\n"
  end

  def unshot_cells
    cells = []
    (0...SIZE).each do |row|
      (0...SIZE).each do |col|
        cells << [row, col] if @states[row][col].nil?
      end
    end
    cells
  end

  def shot?(row, col)
    !@states[row][col].nil?
  end

  def hit?(row, col)
    [:hit, :sunk].include?(@states[row][col])
  end

  def self.cell_name(row, col)
    "#{("A".ord + col).chr}#{row + 1}"
  end

  private

  def cell_symbol(row, col, reveal_ships)
    state = @states[row][col]
    case state
    when :miss then MISS_MARK
    when :hit then HIT_MARK
    when :sunk then SUNK_MARK
    else
      if reveal_ships && ship_at(row, col)
        SHIP_MARK
      else
        WATER
      end
    end
  end

  def ship_at(row, col)
    @ships.find { |ship| ship.includes?([row, col]) }
  end

  def validate_coordinates!(row, col)
    unless row.between?(0, SIZE - 1) && col.between?(0, SIZE - 1)
      raise InvalidCoordinateError, "Coordinates must be within a 10x10 field"
    end
  end

  def reset_field
    @ships = []
    @states = Array.new(SIZE) { Array.new(SIZE) }
  end

  def place_one_ship(size)
    positions = all_positions_for(size)
    raise GameError, "No free spot for a ship of size #{size}" if positions.empty?
    @ships << Ship.new(positions.sample)
  end

  def all_positions_for(size)
    positions = []
    (0...SIZE).each do |row|
      (0...SIZE).each do |col|
        [true, false].each do |horizontal|
          cells = build_cells(row, col, size, horizontal)
          positions << cells if cells && spot_free?(cells)
        end
      end
    end
    positions
  end

  def build_cells(row, col, size, horizontal)
    if horizontal
      return nil if col + size > SIZE
      (col...(col + size)).map { |c| [row, c] }
    else
      return nil if row + size > SIZE
      (row...(row + size)).map { |r| [r, col] }
    end
  end

  def spot_free?(cells)
    cells.all? do |row, col|
      @ships.none? do |ship|
        ship.cells.any? { |sr, sc| (sr - row).abs <= 1 && (sc - col).abs <= 1 }
      end
    end
  end
end