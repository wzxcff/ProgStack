
module InputReader
  def self.read_lines
    if ARGV.empty?
      input = $stdin.binmode.read
      input.force_encoding(Encoding::UTF_8).lines
    else
      path = ARGV.first
      abort "error: file not found: #{path}" unless File.file?(path)

      File.readlines(path, encoding: "UTF-8")
    end
  end
end