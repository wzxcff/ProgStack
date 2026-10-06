def rock_paper_scissors
  winning_rules = {
    "rock"  => "scissors",
    "scissors"  => "paper",
    "paper"   => "rock"
  }

  alias_map = {
    "rk"       => "rock",
    "rock"     => "rock",
    "ppr"      => "paper",
    "paper"    => "paper",
    "scrs"     => "scissors",
    "scissors" => "scissors"
  }

  choices = winning_rules.keys

  user_wins = 0
  pc_wins = 0
  ties = 0
  rounds = 0

  loop do
    print("Your choice (rk, ppr, scrs): ")
    raw_input = gets.chomp.strip.downcase

    if raw_input == "q"
      puts("Thanks for playing!")
      break
    end

    user_choice = alias_map[raw_input]

    unless choices.include?(user_choice)
      puts("No choice found")
      next
    end

    pc_choice = choices.sample
    puts("PC Choose: #{pc_choice}")
    rounds += 1

    if user_choice == pc_choice
      ties += 1
      puts("It's a tie!")
    elsif winning_rules[user_choice] == pc_choice
      user_wins += 1
      puts("You won!")
    else
      pc_wins += 1
      puts("PC Won!")
    end

    puts("\nStats")
    puts("Rounds played: #{rounds}\nUser wins: #{user_wins}\nPC wins: #{pc_wins}\nTies: #{ties}\nq to exit\n------------")
  end
end

rock_paper_scissors