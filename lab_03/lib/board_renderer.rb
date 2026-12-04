class BoardRenderer
  def render(board)
    puts
    puts '  1 2 3 4'
    board.grid.each_with_index do |row, r|
      cells = row.map { |v| v.zero? ? '.' : v.to_s }
      puts "#{r + 1} #{cells.join(' ')}"
    end
    puts
  end
end