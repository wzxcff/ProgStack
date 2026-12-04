require "json"

class Statistics
  FILE_PATH = File.join(__dir__, "..", "data", "statistics.json")

  attr_reader :wins, :losses

  def initialize
    @wins = 0
    @losses = 0
    load!
  end

  def record(win)
    win ? @wins += 1 : @losses += 1
    save!
  end

  def total_games
    @wins + @losses
  end

  def to_s
    "Wins: #{@wins}, Losses: #{@losses}, Games played: #{total_games}"
  end

  private

  def load!
    return unless File.exist?(FILE_PATH)

    data = JSON.parse(File.read(FILE_PATH))
    @wins = data["wins"].to_i
    @losses = data["losses"].to_i
  rescue JSON::ParserError, SystemCallError
    @wins = 0
    @losses = 0
  end

  def save!
    File.write(FILE_PATH, JSON.generate({ "wins" => @wins, "losses" => @losses }))
  rescue SystemCallError
    # Statistics are not critical, ignoring write failures.
  end
end