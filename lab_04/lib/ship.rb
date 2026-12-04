class Ship
  attr_reader :cells, :size

  def initialize(cells)
    @cells = cells
    @size = cells.length
    @hits = 0
  end

  def hit!
    @hits += 1
  end

  def sunk?
    @hits == @size
  end

  def includes?(cell)
    @cells.include?(cell)
  end
end