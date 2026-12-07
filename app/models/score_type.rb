class ScoreType < ApplicationRecord
  validates :name, presence: true, uniqueness: true, inclusion: { in: Cryptic::PUZZLE_TYPES }
  validates :points, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 10,
    less_than_or_equal_to: 1000
  }
end
