require "test_helper"

class LikeTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)
    @tweet = tweets(:one)
    # Clear any existing likes from fixtures
    Like.delete_all
    @like = Like.new(user: @user, tweet: @tweet)
  end

  # Basic validity
  test "should be valid with valid attributes" do
    assert @like.valid?
  end

  # Associations
  test "should belong to user" do
    assert_respond_to @like, :user
    assert_kind_of User, @like.user
  end

  test "should belong to tweet" do
    assert_respond_to @like, :tweet
    assert_kind_of Tweet, @like.tweet
  end

  # Validations - presence
  test "should require user_id" do
    @like.user_id = nil
    assert_not @like.valid?
    assert_includes @like.errors[:user], "must exist"
  end

  test "should require tweet_id" do
    @like.tweet_id = nil
    assert_not @like.valid?
    assert_includes @like.errors[:tweet], "must exist"
  end

  test "should require user to exist" do
    @like.user = nil
    assert_not @like.valid?
    assert_includes @like.errors[:user], "can't be blank"
  end

  test "should require tweet to exist" do
    @like.tweet = nil
    assert_not @like.valid?
    assert_includes @like.errors[:tweet], "can't be blank"
  end

  # Validations - uniqueness
  test "should not allow duplicate likes" do
    @like.save!
    duplicate = Like.new(user: @user, tweet: @tweet)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:user_id], "has already liked this tweet"
  end

  test "should allow user to like multiple tweets" do
    user_two = users(:two)
    tweet_two = Tweet.create!(content: "Another test tweet", user: user_two)

    @like.save!
    second_like = Like.new(user: @user, tweet: tweet_two)
    assert second_like.valid?
  end

  test "should allow tweet to be liked by multiple users" do
    user_two = users(:two)

    @like.save!
    second_like = Like.new(user: user_two, tweet: @tweet)
    assert second_like.valid?
  end

  # Counter cache
  test "should increment tweet likes_count when created" do
    @tweet.update_column(:likes_count, 0)

    assert_difference "@tweet.reload.likes_count", 1 do
      @like.save!
    end
  end

  test "should decrement tweet likes_count when destroyed" do
    @like.save!
    @tweet.reload

    assert_difference "@tweet.reload.likes_count", -1 do
      @like.destroy
    end
  end

  # Database constraints
  test "should be destroyed when user is destroyed" do
    @like.save!

    assert_difference "Like.count", -1 do
      @user.destroy
    end
  end

  test "should be destroyed when tweet is destroyed" do
    @like.save!

    assert_difference "Like.count", -1 do
      @tweet.destroy
    end
  end

  # Database uniqueness constraint
  test "database should enforce unique index on user_id and tweet_id" do
    @like.save!

    assert_raises ActiveRecord::RecordNotUnique do
      # Bypass validations to test database constraint
      duplicate_like = Like.new(user_id: @user.id, tweet_id: @tweet.id)
      duplicate_like.save(validate: false)
    end
  end
end
