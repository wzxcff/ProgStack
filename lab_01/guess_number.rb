def play_game
  secret_number = rand(1..100)
  attempts = 0

  loop do
    print("Your guess: ")
    input = gets.chomp
    guess = input.to_i
    attempts += 1
    if guess < secret_number
      puts "Too low!"
    elsif guess > secret_number
      puts "Too high!"
    else
      puts "Success!\nAttempts used: #{attempts}."
      break
    end
  end
end

play_game