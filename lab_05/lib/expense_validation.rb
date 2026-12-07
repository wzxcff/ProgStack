require 'date'

module ExpenseValidation
  CATEGORIES = %w[food transport study entertainment other].freeze
  MAX_DESCRIPTION = 200

  module_function

  def valid_record?(item)
    return false unless item.is_a?(Hash)

    item['id'].is_a?(Integer) && item['id'].positive? &&
      parse_date(item['date'].to_s) &&
      item['amount_in_kopecks'].is_a?(Integer) && item['amount_in_kopecks'].positive? &&
      CATEGORIES.include?(item['category'].to_s) &&
      item['description'].is_a?(String) && !item['description'].strip.empty? &&
      item['description'].strip.length <= MAX_DESCRIPTION
  end

  def parse_date(str)
    return nil if str.nil? || str.empty?
    return nil unless str.match?(/\A\d{4}-\d{2}-\d{2}\z/)

    Date.strptime(str, '%Y-%m-%d')
  rescue Date::Error
    nil
  end

  def parse_kopecks(str)
    return nil unless str.match?(/\A\d+\z/)

    value = str.to_i
    value.positive? ? value : nil
  end

  def kopecks_to_hryvnias(kopecks)
    format('%.2f', kopecks / 100.0)
  end
end