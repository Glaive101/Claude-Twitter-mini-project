# frozen_string_literal: true

require "test_helper"

class TweetParserServiceTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @mentioned_user = users(:two)
  end

  test "should parse hashtags from tweet content" do
    tweet = Tweet.create(user: @user, content: "Hello #ruby and #rails world!")

    assert_equal 2, tweet.hashtags.count
    assert_includes tweet.hashtags.map(&:name), "ruby"
    assert_includes tweet.hashtags.map(&:name), "rails"
  end

  test "should parse mentions from tweet content" do
    tweet = Tweet.create(user: @user, content: "Hey @#{@mentioned_user.username} check this out!")

    assert_equal 1, tweet.mentions.count
    assert_equal @mentioned_user, tweet.mentioned_users.first
  end

  test "should parse both hashtags and mentions" do
    tweet = Tweet.create(user: @user, content: "Hey @#{@mentioned_user.username} check out #ruby!")

    assert_equal 1, tweet.hashtags.count
    assert_equal 1, tweet.mentions.count
  end

  test "should handle multiple identical hashtags" do
    tweet = Tweet.create(user: @user, content: "#ruby is awesome #ruby #ruby")

    assert_equal 1, tweet.hashtags.count
    assert_equal "ruby", tweet.hashtags.first.name
  end

  test "should ignore non-existent users in mentions" do
    tweet = Tweet.create(user: @user, content: "Hey @nonexistentuser123 what's up?")

    assert_equal 0, tweet.mentions.count
  end

  test "should handle hashtags with underscores and numbers" do
    tweet = Tweet.create(user: @user, content: "Check out #ruby_on_rails2024 and #web3_dev!")

    assert_equal 2, tweet.hashtags.count
    assert_includes tweet.hashtags.map(&:name), "ruby_on_rails2024"
    assert_includes tweet.hashtags.map(&:name), "web3_dev"
  end

  test "should be case-insensitive for hashtags" do
    tweet1 = Tweet.create(user: @user, content: "I love #Ruby")
    tweet2 = Tweet.create(user: @user, content: "I love #ruby")

    assert_equal tweet1.hashtags.first, tweet2.hashtags.first
  end

  test "should be case-insensitive for mentions" do
    tweet = Tweet.create(user: @user, content: "Hey @#{@mentioned_user.username.upcase} what's up?")

    assert_equal 1, tweet.mentions.count
    assert_equal @mentioned_user, tweet.mentioned_users.first
  end

  test "should not create duplicate tweet_hashtags" do
    tweet = Tweet.create(user: @user, content: "#ruby")

    assert_no_difference "TweetHashtag.count" do
      # Try to parse again
      TweetParserService.new(tweet).parse
    end
  end

  test "should not create duplicate mentions" do
    tweet = Tweet.create(user: @user, content: "@#{@mentioned_user.username}")

    assert_no_difference "Mention.count" do
      # Try to parse again
      TweetParserService.new(tweet).parse
    end
  end
end
