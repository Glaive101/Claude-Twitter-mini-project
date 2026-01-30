# frozen_string_literal: true

# Service object for parsing and extracting hashtags and mentions from tweet content.
# Automatically creates associations between tweets and the entities they reference.
#
# Usage:
#   TweetParserService.new(tweet).parse
#
# This service is called automatically via an after_create callback on the Tweet model.
class TweetParserService
  # Matches hashtags in format: #word (letters, numbers, underscores)
  HASHTAG_REGEX = /#([a-zA-Z0-9_]+)/

  # Matches mentions in format: @username (letters, numbers, underscores)
  MENTION_REGEX = /@([a-zA-Z0-9_]+)/

  def initialize(tweet)
    @tweet = tweet
  end

  # Main entry point: parses both hashtags and mentions from tweet content
  def parse
    parse_hashtags
    parse_mentions
  end

  private

  # Extracts hashtags from tweet content and creates associations.
  # Hashtags are normalized to lowercase and must contain at least one letter.
  # Pure numeric hashtags (e.g., #100) are ignored.
  def parse_hashtags
    hashtag_names = @tweet.content.scan(HASHTAG_REGEX).flatten.map(&:downcase).uniq

    hashtag_names.each do |name|
      # Skip if hashtag contains no letters (e.g., #100)
      next unless name.match?(/[a-zA-Z]/)

      hashtag = Hashtag.find_or_create_by(name: name)
      @tweet.tweet_hashtags.find_or_create_by(hashtag: hashtag)
    end
  end

  # Extracts mentions from tweet content and creates associations.
  # Only creates mentions for users that exist in the database.
  # Matching is case-insensitive to handle @UserName and @username equivalently.
  def parse_mentions
    usernames = @tweet.content.scan(MENTION_REGEX).flatten.uniq

    usernames.each do |username|
      # Case-insensitive lookup since usernames are normalized to lowercase in DB
      user = User.find_by('LOWER(username) = ?', username.downcase)
      next unless user

      @tweet.mentions.find_or_create_by(user: user)
    end
  end
end
