require_relative 'board'
require_relative 'board_renderer'
require_relative 'move_reader'
require_relative 'constants'

class SudokuGame
  def initialize(board = Board.new(INITIAL_BOARD))
    @board = board
    @renderer = BoardRenderer.new
    @reader = MoveReader.new
    @moves = 0
    @errors = 0
  end

  def play
    print_intro
    @renderer.render(@board)

    loop do
      result = @reader.read

      break finish if result == :quit || result == [:eof, nil]

      if result.is_a?(Array) && result.first == :invalid
        puts result.last
        @errors += 1
        next
      end

      _, row, col, number = result
      break if apply_move(row, col, number)
    end

    puts "Moves made: #{@moves}, invalid attempts: #{@errors}."
  end

  private

  def print_intro
    puts 'Welcome to the 4x4 Sudoku game!'
    puts 'Fill every empty cell so each row, column and 2x2 block has 1-4 once.'
  end

  def apply_move(row, col, number)
    if @board.clue?(row, col)
      puts "Cell (#{row + 1}, #{col + 1}) is an initial clue and cannot be changed."
      @errors += 1
      return false
    end

    unless @board.move_allowed?(row, col, number)
      puts "#{number} breaks the rules for cell (#{row + 1}, #{col + 1})."
      @errors += 1
      return false
    end

    @board.place(row, col, number)
    @moves += 1
    @renderer.render(@board)

    if @board.complete?
      puts 'Congratulations! The puzzle is solved correctly.'
      return true
    end

    false
  end

  def finish
    puts 'Game finished. Thanks for playing!'
    true
  end
end