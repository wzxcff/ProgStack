class EventBus
  Subscriber = Struct.new(:id, :handler)

  def initialize
    @subscribers = Hash.new { |hash, key| hash[key] = [] }
    @middlewares = []
    @filters = Hash.new { |hash, key| hash[key] = [] }
    @error_handler = nil
    @events = []
    @delivered = 0
    @errors = 0
    @next_id = 0
  end

  def subscribe(event, &block)
    raise ArgumentError, "subscribe requires a block" unless block

    @next_id += 1
    @subscribers[event] << Subscriber.new(@next_id, block)
    @next_id
  end

  def unsubscribe(event, id)
    @subscribers[event].reject! { |subscriber| subscriber.id == id }
  end

  def use(middleware)
    raise ArgumentError, "middleware must respond to #call" unless middleware.respond_to?(:call)

    @middlewares << middleware
    self
  end

  def add_filter(event, predicate)
    raise ArgumentError, "filter must respond to #call" unless predicate.respond_to?(:call)

    @filters[event] << predicate
    self
  end

  def on_error(&block)
    @error_handler = block
    self
  end

  def publish(event, payload)
    return nil unless allowed?(event, payload)

    result = invoke_chain(event, payload)
    @events << { event: event, status: :dropped, errors: 0 } if result.nil?
    result
  end

  def stats
    {
      published: @events.size,
      delivered: @delivered,
      errors: @events.sum { |record| record[:errors] },
      rejected: @events.count { |record| record[:status] == :rejected }
    }
  end

  private

  def allowed?(event, payload)
    ok = @filters[event].all? { |predicate| predicate.call(payload) }
    @events << { event: event, status: ok ? :ok : :rejected, errors: 0 } unless ok
    ok
  end

  def invoke_chain(event, payload)
    handlers = ->(data) { dispatch(event, data) }
    chain = @middlewares.reverse.inject(handlers) do |next_handler, middleware|
      ->(data) { middleware.call(data, next_handler) }
    end
    chain.call(payload)
  end

  def dispatch(event, payload)
    errors_before = @errors
    @subscribers[event].each do |subscriber|
      begin
        subscriber.handler.call(payload)
        @delivered += 1
      rescue StandardError => e
        @errors += 1
        @error_handler&.call(event, e, subscriber.id)
      end
    end
    @events << { event: event, status: :processed, errors: @errors - errors_before }
    payload
  end
end

def create_rate_limiter(limit)
  count = 0
  lambda do |payload, next_handler|
    if count >= limit
      nil
    else
      count += 1
      next_handler.call(payload)
    end
  end
end