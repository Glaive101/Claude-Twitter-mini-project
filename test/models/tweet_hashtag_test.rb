require "test_helper"

class TweetHashtagTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)
    @tweet = tweets(:one)
    # Find or create to avoid uniqueness errors
    @hashtag = Hashtag.find_or_create_by!(name: "testhashtag#{rand(10000)}")
    @tweet_hashtag = TweetHashtag.new(tweet: @tweet, hashtag: @hashtag)
  end

  # Basic validity
  test "should be valid with valid attributes" do
    assert @tweet_hashtag.valid?
  end

  # Associations
  test "should belong to tweet" do
    assert_respond_to @tweet_hashtag, :tweet
    assert_kind_of Tweet, @tweet_hashtag.tweet
  end

  test "should belong to hashtag" do
    assert_respond_to @tweet_hashtag, :hashtag
    assert_kind_of Hashtag, @tweet_hashtag.hashtag
  end

  # Validations - presence via associations
  test "should require tweet" do
    @tweet_hashtag.tweet = nil
    assert_not @tweet_hashtag.valid?
  end

  test "should require hashtag" do
    @tweet_hashtag.hashtag = nil
    assert_not @tweet_hashtag.valid?
  end

  # Validations - uniqueness
  test "should not allow duplicate tweet-hashtag pairs" do
    @tweet_hashtag.save!
    duplicate = TweetHashtag.new(tweet: @tweet, hashtag: @hashtag)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:hashtag_id], "has already been taken"
  end

  test "should allow same hashtag on different tweets" do
    @tweet_hashtag.save!

    user_two = users(:two)
    tweet_two = Tweet.create!(content: "Another test tweet", user: user_two)
    second_association = TweetHashtag.new(tweet: tweet_two, hashtag: @hashtag)

    assert second_association.valid?
  end

  test "should allow different hashtags on same tweet" do
    @tweet_hashtag.save!

    hashtag_two = Hashtag.create!(name: "diffhashtag#{rand(10000)}")
    second_association = TweetHashtag.new(tweet: @tweet, hashtag: hashtag_two)

    assert second_association.valid?
  end

  # Cascade deletes
  test "should be destroyed when tweet is destroyed" do
    # Create fresh tweet to avoid conflicts
    user = users(:one)
    fresh_tweet = Tweet.create!(user: user, content: "Test tweet for deletion")
    fresh_hashtag = Hashtag.create!(name: "deletetest#{rand(10000)}")
    fresh_association = TweetHashtag.create!(tweet: fresh_tweet, hashtag: fresh_hashtag)

    assert_difference "TweetHashtag.count", -1 do
      fresh_tweet.destroy
    end
  end

  test "should be destroyed when hashtag is destroyed" do
    @tweet_hashtag.save!

    assert_difference "TweetHashtag.count", -1 do
      @hashtag.destroy
    end
  end

  # Database constraint test
  test "database should enforce unique index on tweet_id and hashtag_id" do
    @tweet_hashtag.save!

    assert_raises ActiveRecord::RecordNotUnique do
      duplicate = TweetHashtag.new(tweet_id: @tweet.id, hashtag_id: @hashtag.id)
      duplicate.save(validate: false)
    end
  end

  # Integration with models
  test "tweet should access hashtags through tweet_hashtags" do
    @tweet_hashtag.save!
    @tweet.reload

    assert_includes @tweet.hashtags, @hashtag
  end

  test "hashtag should access tweets through tweet_hashtags" do
    @tweet_hashtag.save!
    @hashtag.reload

    assert_includes @hashtag.tweets, @tweet
  end
end
