require_relative "lib/cake"
require_relative "lib/cutter"
require_relative "lib/renderer"
require_relative "lib/input_reader"

lines = InputReader.read_lines.reject { |line| line.strip.empty? }

begin
  cake = Cake.new(lines)
rescue ArgumentError => e
  abort "error: #{e.message}"
end

if cake.raisin_count.zero?
  abort "error: the cake has no raisins"
end

unless (cake.area % cake.raisin_count).zero?
  abort "error: cake area #{cake.area} cannot be split into " \
        "#{cake.raisin_count} equal pieces"
end

solutions = Cutter.new(cake).all_solutions
if solutions.empty?
  abort "error: no valid cut found"
end

best = Cutter.best(solutions)
Renderer.print_pieces(best, cake)