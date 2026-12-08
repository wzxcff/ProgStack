require_relative 'order_system'

ORDERS = [
  Order.new(id: 1, customer: 'Alice',   amount: 1500, status: 'paid',      category: 'electronics'),
  Order.new(id: 2, customer: 'Bob',     amount: 800,  status: 'pending',   category: 'books'),
  Order.new(id: 3, customer: 'Carol',   amount: 120,  status: 'cancelled', category: 'clothing'),
  Order.new(id: 4, customer: 'Dave',    amount: 45,   status: 'paid',      category: 'books'),
  Order.new(id: 5, customer: 'Eve',     amount: 2000, status: 'pending',   category: 'electronics')
].freeze

puts '--- Sample orders ---'
ORDERS.each { |order| puts order }

puts "\n--- 1. Filtering (block) ---"
big_paid = OrderSystem.filter_orders(ORDERS) { |o| o.status == 'paid' && o.amount > 500 }
big_paid.each { |order| puts order }

books = OrderSystem.filter_orders(ORDERS) { |o| o.category == 'books' }
books.each { |order| puts order }

puts "\n--- 2. Discounts (lambdas) ---"
puts "10% rule on order #1: #{OrderSystem.apply_discount(ORDERS[0], OrderSystem::BIG_ORDER_DISCOUNT)}"
puts "5% rule on order #2:  #{OrderSystem.apply_discount(ORDERS[1], OrderSystem::BOOKS_DISCOUNT)}"
puts "15% rule on order #3: #{OrderSystem.apply_discount(ORDERS[2], OrderSystem::ELECTRONICS_DISCOUNT)}"
puts "Original data unchanged: #{ORDERS[0].amount == 1500 && ORDERS[1].amount == 800}"

puts "\n--- 3. Processing (Proc) ---"
describe = proc { |order| puts "Description: #{order.customer} ordered #{order.category} for $#{order.amount}" }
OrderSystem.process_orders(ORDERS, describe)

puts "\n--- 4. Statistics ---"
stats = OrderSystem.statistics(ORDERS)
puts "Total orders:     #{stats[:total_count]}"
puts "Paid orders:      #{stats[:paid_count]}"
puts "Paid total:       $#{stats[:total_amount]}"
puts "Paid average:     $#{stats[:average_amount]}"

puts "\n--- Edge cases ---"
empty_stats = OrderSystem.statistics([])
puts "Empty list stats: #{empty_stats}"
puts "Filter on empty list: #{OrderSystem.filter_orders([]) { |o| o.amount > 0 }.inspect}"
puts "apply_discount does not mutate original: #{begin
  before = ORDERS[4].amount
  OrderSystem.apply_discount(ORDERS[4], OrderSystem::ELECTRONICS_DISCOUNT)
  ORDERS[4].amount == before
end}"
