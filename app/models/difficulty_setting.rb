class DifficultySetting < ApplicationRecord
  validates :name,
    inclusion: { in: Cryptic::DIFFICULTIES },
    uniqueness: true

  validates :multiplier, numericality: {
    greater_than: 0,
    less_than_or_equal_to: 5
  }
end
