
class Cutter
  def initialize(cake)
    @row_count = cake.rows.length
    @col_count = cake.cols
    @raisins = cake.raisins
    @piece_area = cake.area / cake.raisin_count
    @covered = Array.new(@row_count) { Array.new(@col_count, false) }
    @pieces = []
    @solutions = []
  end

  def all_solutions
    search
    @solutions
  end

  def self.best(solutions)
    solutions.max_by do |pieces|
      widths = pieces.map { |_r, _c, _h, w| w }
      heights = pieces.map { |_r, _c, h, _w| h }
      [widths, heights]
    end
  end

  private

  def search
    cell = first_free_cell
    if cell.nil?
      @solutions << @pieces.dup
      return
    end

    row, col = cell
    each_candidate(row, col) do |height, width|
      cover(row, col, height, width, true)
      @pieces << [row, col, height, width]

      search

      @pieces.pop
      cover(row, col, height, width, false)
    end
  end

  def first_free_cell
    (0...@row_count).each do |r|
      (0...@col_count).each do |c|
        return [r, c] unless @covered[r][c]
      end
    end
    nil
  end

  def each_candidate(row, col)
    (1..(@col_count - col)).each do |width|
      next unless (@piece_area % width).zero?

      height = @piece_area / width
      next if height > @row_count - row
      next unless rectangle_free?(row, col, height, width)
      next unless raisins_inside(row, col, height, width) == 1

      yield height, width
    end
  end

  def rectangle_free?(row, col, height, width)
    (row...row + height).all? { |r| @covered[r][col, width].none? }
  end

  def raisins_inside(row, col, height, width)
    @raisins.count do |r, c|
      (row...row + height).cover?(r) && (col...col + width).cover?(c)
    end
  end

  def cover(row, col, height, width, value)
    (row...row + height).each do |r|
      (col...col + width).each { |c| @covered[r][c] = value }
    end
  end
end