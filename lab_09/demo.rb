require_relative "event_bus"

bus = EventBus.new

bus.on_error do |event, error, subscriber_id|
  puts "  [error handler] event=#{event} subscriber=#{subscriber_id} error=#{error.message}"
end

bus.use(->(payload, next_handler) {
  puts "  middleware A sees #{payload.inspect}"
  next_handler.call(payload)
})
bus.use(->(payload, next_handler) {
  puts "  middleware B transforms payload"
  next_handler.call(payload.merge(from: "B"))
})

bus.add_filter(:order, ->(payload) { payload[:amount].positive? })

id1 = bus.subscribe(:order) { |payload| puts "  handler 1: #{payload.inspect}" }
bad_id = bus.subscribe(:order) { |_payload| raise "handler boom" }
bus.subscribe(:order) { |payload| puts "  handler 3 still runs: #{payload[:amount]}" }

puts "--- normal publish"
bus.publish(:order, { amount: 100 })

puts "--- rejected by filter"
bus.publish(:order, { amount: -5 })

puts "--- unsubscribe removes only the faulty handler"
bus.unsubscribe(:order, bad_id)
bus.publish(:order, { amount: 50 })

puts "--- rate limiter closure (limit 2)"
limiter = create_rate_limiter(2)
bus.use(limiter)
3.times { |i| puts "  publish #{i + 1}: #{bus.publish(:ping, { n: i }).inspect}" }

puts "--- stats"
bus.stats.each { |key, value| puts "  #{key}: #{value}" }