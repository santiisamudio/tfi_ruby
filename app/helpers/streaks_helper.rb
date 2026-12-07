module StreaksHelper
  def days_count(days)
    pluralize(days, "día", plural: "días")
  end
end
