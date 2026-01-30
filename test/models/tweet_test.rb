# frozen_string_literal: true

require "test_helper"

class TweetTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)
    @tweet = @user.tweets.build(content: "Test tweet content")
  end

  test "should be valid with valid attributes" do
    assert @tweet.valid?
  end

  test "should belong to a user" do
    assert_respond_to @tweet, :user
  end

  test "content should be present" do
    @tweet.content = "   "
    assert_not @tweet.valid?
    assert_includes @tweet.errors[:content], "can't be blank"
  end

  test "content should not be too long" do
    @tweet.content = "a" * 281
    assert_not @tweet.valid?
    assert_includes @tweet.errors[:content], "is too long (maximum is 280 characters)"
  end

  test "content should accept exactly 280 characters" do
    @tweet.content = "a" * 280
    assert @tweet.valid?
  end

  test "should order tweets by created_at descending by default" do
    # Clear existing tweets first
    Tweet.destroy_all

    first = @user.tweets.create!(content: "First tweet")
    sleep 0.1
    second = @user.tweets.create!(content: "Second tweet")
    sleep 0.1
    third = @user.tweets.create!(content: "Third tweet")

    tweets = Tweet.all
    assert_equal "Third tweet", tweets.first.content
    assert_equal "First tweet", tweets.last.content
  end

  test "should be destroyed when user is destroyed" do
    @tweet.save
    tweet_count = @user.tweets.count

    assert_difference "Tweet.count", -tweet_count do
      @user.destroy
    end
  end

  # Associations
  test "should have many hashtags through tweet_hashtags" do
    assert_respond_to @tweet, :hashtags
  end

  test "should have many tweet_hashtags" do
    assert_respond_to @tweet, :tweet_hashtags
  end

  test "should have many mentions" do
    assert_respond_to @tweet, :mentions
  end

  test "should have many mentioned_users" do
    assert_respond_to @tweet, :mentioned_users
  end

  test "should have many likes" do
    assert_respond_to @tweet, :likes
  end

  # Cascade deletes for associations
  test "tweet_hashtags should be destroyed when tweet is destroyed" do
    @tweet.save!
    hashtag = Hashtag.find_or_create_by!(name: "deletetest#{rand(10000)}")
    TweetHashtag.create!(tweet: @tweet, hashtag: hashtag)

    assert_difference "TweetHashtag.count", -1 do
      @tweet.destroy
    end
  end

  test "mentions should be destroyed when tweet is destroyed" do
    @tweet.save!
    mentioned_user = users(:two)
    Mention.create!(tweet: @tweet, user: mentioned_user)

    assert_difference "Mention.count", -1 do
      @tweet.destroy
    end
  end

  test "likes should be destroyed when tweet is destroyed" do
    @tweet.save!
    Like.create!(user: @user, tweet: @tweet)

    assert_difference "Like.count", -1 do
      @tweet.destroy
    end
  end

  # Hashtag parsing tests
  test "should automatically parse hashtags on creation" do
    tweet = Tweet.create!(user: @user, content: "Testing #ruby and #rails")
    assert_equal 2, tweet.hashtags.count
    assert_includes tweet.hashtags.map(&:name), "ruby"
    assert_includes tweet.hashtags.map(&:name), "rails"
  end

  test "should handle tweets without hashtags" do
    tweet = Tweet.create!(user: @user, content: "Just a regular tweet")
    assert_equal 0, tweet.hashtags.count
  end

  test "should handle multiple identical hashtags" do
    tweet = Tweet.create!(user: @user, content: "I love #ruby #ruby #ruby")
    assert_equal 1, tweet.hashtags.count
    assert_equal "ruby", tweet.hashtags.first.name
  end

  # Mention parsing tests
  test "should automatically parse mentions on creation" do
    mentioned_user = users(:two)
    tweet = Tweet.create!(user: @user, content: "Hey @#{mentioned_user.username} check this out")
    assert_equal 1, tweet.mentions.count
    assert_includes tweet.mentioned_users, mentioned_user
  end

  test "should handle tweets without mentions" do
    tweet = Tweet.create!(user: @user, content: "Just a regular tweet")
    assert_equal 0, tweet.mentions.count
  end

  test "should ignore non-existent users in mentions" do
    tweet = Tweet.create!(user: @user, content: "Hey @nonexistentuser123")
    assert_equal 0, tweet.mentions.count
  end

  # Edge cases
  test "should handle single character content" do
    @tweet.content = "A"
    assert @tweet.valid?
  end

  test "should handle content with special characters" do
    @tweet.content = "Hello! How are you? 👋 #greeting"
    assert @tweet.valid?
  end

  test "should handle content with emojis" do
    @tweet.content = "🚀 Launching something new! 🎉"
    assert @tweet.valid?
  end

  test "should handle content with newlines" do
    @tweet.content = "Line 1\nLine 2\nLine 3"
    assert @tweet.valid?
  end

  test "should handle content with URLs" do
    @tweet.content = "Check out https://example.com for more info!"
    assert @tweet.valid?
  end

  test "should trim whitespace from content" do
    @tweet.content = "   "
    assert_not @tweet.valid?
    assert_includes @tweet.errors[:content], "can't be blank"
  end

  # Content length boundary tests
  test "should accept content with exactly 1 character" do
    @tweet.content = "x"
    assert @tweet.valid?
  end

  test "should accept content with exactly 280 characters" do
    @tweet.content = "x" * 280
    assert @tweet.valid?
  end

  test "should reject content with 281 characters" do
    @tweet.content = "x" * 281
    assert_not @tweet.valid?
  end

  # Combined hashtags and mentions
  test "should parse both hashtags and mentions in same tweet" do
    mentioned_user = users(:two)
    tweet = Tweet.create!(
      user: @user,
      content: "Hey @#{mentioned_user.username} check out #ruby and #rails!"
    )

    assert_equal 2, tweet.hashtags.count
    assert_equal 1, tweet.mentions.count
    assert_includes tweet.hashtags.map(&:name), "ruby"
    assert_includes tweet.hashtags.map(&:name), "rails"
    assert_includes tweet.mentioned_users, mentioned_user
  end

  # Likes counter cache
  test "should have likes_count attribute" do
    @tweet.save!
    assert_respond_to @tweet, :likes_count
  end

  test "likes_count should default to 0" do
    tweet = Tweet.create!(user: @user, content: "New tweet")
    tweet.reload
    assert_equal 0, tweet.likes_count
  end

  test "likes_count should increment when liked" do
    @tweet.save!
    @tweet.update_column(:likes_count, 0)

    Like.create!(user: @user, tweet: @tweet)
    @tweet.reload

    assert_equal 1, @tweet.likes_count
  end

  test "likes_count should decrement when unliked" do
    @tweet.save!
    like = Like.create!(user: @user, tweet: @tweet)
    @tweet.reload
    initial_count = @tweet.likes_count

    like.destroy
    @tweet.reload

    assert_equal initial_count - 1, @tweet.likes_count
  end
end
