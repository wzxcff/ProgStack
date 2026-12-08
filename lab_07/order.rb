Order = Struct.new(:id, :customer, :amount, :status, :category, keyword_init: true) do
  def with(new_attributes)
    self.class.new(to_h.merge(new_attributes))
  end

  def to_s
    "##{id} #{customer}: $#{format('%.2f', amount)} (#{status}, #{category})"
  end
end
