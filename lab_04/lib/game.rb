require_relative "board"
require_relative "computer_player"
require_relative "errors"

class Game
  MAX_SHOTS_PER_SIDE = Board::SIZE * Board::SIZE

  attr_reader :player_board, :computer_board, :computer, :winner

  def initialize
    @player_board = Board.new
    @computer_board = Board.new
    @computer = ComputerPlayer.new
    @player_board.place_ships!
    @computer_board.place_ships!
    @computer.set_board(@player_board)
    @winner = nil
  end

  def all_sunk?(board)
    board.ships.all?(&:sunk?)
  end

  def game_over?
    !@winner.nil?
  end

  def player_shoot(row, col)
    raise GameError, "The game is already over" if game_over?

    result = @computer_board.shoot(row, col)
    check_winner(:player)
    result
  end

  def computer_turn
    raise GameError, "The game is already over" if game_over?

    row, col = @computer.next_shot
    result = @player_board.shoot(row, col)
    check_winner(:computer)
    { cell: row, col: col, result: result }
  end

  private

  def check_winner(side)
    board = side == :player ? @computer_board : @player_board
    @winner = side if all_sunk?(board)
  end
end