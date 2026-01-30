# frozen_string_literal: true

class Like < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :tweet, counter_cache: true

  # Validations
  validates :user_id, uniqueness: { scope: :tweet_id, message: "has already liked this tweet" }

  # Ensure user and tweet exist
  validates :user, presence: true
  validates :tweet, presence: true
end
