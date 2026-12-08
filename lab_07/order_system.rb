require_relative 'order'

module OrderSystem
  BIG_ORDER_DISCOUNT = lambda { |order|
    order.amount > 1000 ? 0.10 : 0.0
  }

  BOOKS_DISCOUNT = lambda { |order|
    order.category == 'books' ? 0.05 : 0.0
  }

  ELECTRONICS_DISCOUNT = lambda { |order|
    order.category == 'electronics' ? 0.15 : 0.0
  }

  DISCOUNTS = [BIG_ORDER_DISCOUNT, BOOKS_DISCOUNT, ELECTRONICS_DISCOUNT].freeze

  def self.filter_orders(orders, &condition)
    orders.select { |order| condition.call(order) }
  end

  def self.apply_discount(order, rule)
    rate = rule.call(order)
    order.with(amount: (order.amount * (1 - rate)).round(2))
  end

  def self.process_orders(orders, operation)
    orders.each { |order| operation.call(order) }
  end

  def self.statistics(orders)
    total_count = orders.size
    paid = orders.select { |order| order.status == 'paid' }
    total_amount = paid.map(&:amount).reduce(0.0, :+)
    average_amount = paid.empty? ? 0.0 : (total_amount / paid.size).round(2)

    {
      total_count: total_count,
      paid_count: paid.size,
      total_amount: total_amount.round(2),
      average_amount: average_amount
    }
  end
end
