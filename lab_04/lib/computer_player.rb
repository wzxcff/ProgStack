require_relative "board"
require_relative "errors"

class ComputerPlayer
  def initialize
    @board = nil
    @shot_history = []
  end

  def set_board(board)
    @board = board
    @shot_history = []
  end

  def next_shot
    cell = hunt_or_target
    @shot_history << cell
    cell
  end

  def has_shot?(row, col)
    @shot_history.include?([row, col])
  end

  private

  def hunt_or_target
    hit_cells = wounded_ship_cells
    return pick_neighbor(hit_cells.sample) if hit_cells.any?

    pick_random_cell
  end

  def wounded_ship_cells
    @board.ships.select { |ship| !ship.sunk? }
             .flat_map(&:cells)
             .select { |row, col| @board.hit?(row, col) }
  end

  def pick_neighbor(cell)
    row, col = cell
    neighbours = [[row - 1, col], [row + 1, col], [row, col - 1], [row, col + 1]]
                 .select { |r, c| on_board?(r, c) && !@board.shot?(r, c) }
    neighbours.sample || pick_random_cell
  end

  def pick_random_cell
    cells = @board.unshot_cells
    raise GameError, "No unshot cells left on the board" if cells.empty?
    cells.sample
  end

  def on_board?(row, col)
    row.between?(0, Board::SIZE - 1) && col.between?(0, Board::SIZE - 1)
  end
end