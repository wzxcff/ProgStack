module Renderer
  def self.render(piece, cake)
    row, col, height, width = piece
    (0...height).map { |i| cake.rows[row + i][col, width] }
  end

  def self.print_pieces(pieces, cake)
    puts "["
    pieces.each_with_index do |piece, index|
      puts "," unless index.zero?
      puts render(piece, cake)
    end
    puts "]"
  end
end