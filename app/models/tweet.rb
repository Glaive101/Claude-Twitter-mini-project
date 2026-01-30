# frozen_string_literal: true

class Tweet < ApplicationRecord
  belongs_to :user

  has_many :tweet_hashtags, dependent: :destroy
  has_many :hashtags, through: :tweet_hashtags

  has_many :mentions, dependent: :destroy
  has_many :mentioned_users, through: :mentions, source: :user

  has_many :likes, dependent: :destroy

  validates :content, presence: true, length: { maximum: 280 }

  after_create :parse_content

  default_scope { order(created_at: :desc) }

  private

  def parse_content
    TweetParserService.new(self).parse
  end
end
