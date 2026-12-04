require_relative "../lib/game"
require_relative "../lib/input_parser"
require_relative "../lib/statistics"

module Battleship
  module Console
    RULES = <<~RULES
      --- Rules of Battleship ---
      1. Each side has a 10x10 field and 10 ships:
         1 ship of 4 cells, 2 ships of 3 cells, 3 ships of 2 cells
         and 4 ships of 1 cell.
      2. Ships cannot overlap or touch each other, even diagonally.
      3. On your turn type a cell like "B5" (letter A-J, number 1-10).
      4. You are told after every shot: miss, hit, or ship sunk.
      5. The game ends when one side has sunk all enemy ships.
    RULES

    def self.print_boards(game)
      puts "\nYour field:"
      puts game.player_board.to_s(reveal_ships: true)
      puts "Enemy field:"
      puts game.computer_board.to_s
    end

    def self.ask_for_shot(game)
      loop do
        print "Your shot (e.g. B5): "
        input = $stdin.gets
        if input.nil?
          puts "\nNo input received, exiting."
          exit(0)
        end

        begin
          row, col = InputParser.parse_coordinates(input)
          cell = Board.cell_name(row, col)
          if game.computer_board.shot?(row, col)
            puts "You have already shot at #{cell}. Try another cell."
            next
          end
          return [row, col]
        rescue InvalidCoordinateError, AlreadyShotError => e
          puts e.message
        end
      end
    end

    def self.play_round
      game = Game.new
      puts "\nA new game has started. Good luck!"
      puts "Legend: S - your ship, X - hit, M - miss, # - sunk ship."

      until game.game_over?
        print_boards(game)

        begin
          row, col = ask_for_shot(game)
          result = game.player_shoot(row, col)
          report_shot("You", Board.cell_name(row, col), result)
        rescue GameError => e
          puts e.message
          next
        end

        break if game.game_over?

        shot = game.computer_turn
        report_shot("Computer", Board.cell_name(shot[:cell], shot[:col]), shot[:result])
      end

      print_boards(game)
      if game.winner == :player
        puts "You won! All enemy ships are sunk."
      else
        puts "The computer won. All your ships are sunk."
      end
      game.winner
    end

    def self.report_shot(who, cell, result)
      message =
        case result
        when :miss then "#{who} shot #{cell}: miss."
        when :hit then "#{who} shot #{cell}: hit!"
        when :sunk then "#{who} shot #{cell}: ship sunk!"
        end
      puts message
    end

    def self.main_menu
      stats = Statistics.new
      loop do
        puts "\n=== Battleship ==="
        puts "#{stats}"
        puts "1) Start a new game"
        puts "2) Show the rules"
        puts "3) Exit"
        print "Choose an option: "
        input = $stdin.gets

        case input&.strip
        when "1"
          winner = play_round
          stats.record(winner == :player)
        when "2"
          puts RULES
        when "3"
          puts "Bye!"
          return
        else
          puts "Unknown option. Please enter 1, 2 or 3."
        end
      end
    end
  end
end