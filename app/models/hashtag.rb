# frozen_string_literal: true

class Hashtag < ApplicationRecord
  has_many :tweet_hashtags, dependent: :destroy
  has_many :tweets, through: :tweet_hashtags

  validates :name, presence: true, uniqueness: { case_sensitive: false }, format: { with: /\A(?=.*[a-zA-Z])[a-zA-Z0-9_]+\z/ }

  before_validation :normalize_name

  private

  def normalize_name
    self.name = name.to_s.downcase.strip if name.present?
  end
end
