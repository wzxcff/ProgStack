require_relative 'constants'

class Board
  attr_reader :grid

  def initialize(grid)
    @grid = grid.map(&:dup)
  end

  def clue?(row, col)
    @grid[row][col] != EMPTY
  end

  def value_at(row, col)
    @grid[row][col]
  end

  def place(row, col, number)
    @grid[row][col] = number
  end

  def move_allowed?(row, col, number)
    row_ok?(row, col, number) &&
      col_ok?(row, col, number) &&
      block_ok?(row, col, number)
  end

  def filled?
    @grid.all? { |row| row.none? { |v| v.zero? } }
  end

  def complete?
    return false unless filled?

    valid_line = ->(line) { line.sort == (1..SIZE).to_a }
    rows_ok = @grid.all? { |row| valid_line.call(row) }
    cols_ok = (0...SIZE).all? { |c| valid_line.call(@grid.map { |row| row[c] }) }
    blocks_ok = (0...BLOCKS_PER_SIDE).all? do |br|
      (0...BLOCKS_PER_SIDE).all? do |bc|
        cells = []
        BLOCK_SIZE.times do |dr|
          BLOCK_SIZE.times { |dc| cells << @grid[br * BLOCK_SIZE + dr][bc * BLOCK_SIZE + dc] }
        end
        valid_line.call(cells)
      end
    end
    rows_ok && cols_ok && blocks_ok
  end

  private

  def row_ok?(row, _col, number)
    @grid[row].none? { |v| v == number }
  end

  def col_ok?(row, col, number)
    @grid.all? { |r| r[col] != number }
  end

  def block_ok?(row, col, number)
    block_row = (row / BLOCK_SIZE) * BLOCK_SIZE
    block_col = (col / BLOCK_SIZE) * BLOCK_SIZE
    BLOCK_SIZE.times do |dr|
      BLOCK_SIZE.times do |dc|
        return false if @grid[block_row + dr][block_col + dc] == number
      end
    end
    true
  end
end