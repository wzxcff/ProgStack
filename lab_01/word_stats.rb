def word_stats(text)
  words = text.split
  if words.empty?
    puts("Text is empty")
    nil
  end

  total_count = words.length
  longest_word = words.max_by(&:length)
  unique_count = words.map(&:downcase).uniq.length

  puts("Total words: #{total_count}\nLongest word: #{longest_word}\nUnique words: #{unique_count}")
end

word_stats("Ruby is fun and ruby is powerful")