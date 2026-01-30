require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      email: "test@example.com",
      username: "testuser",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "should be valid with valid attributes" do
    assert @user.valid?
  end

  # Username validations
  test "should require username" do
    @user.username = nil
    assert_not @user.valid?
    assert_includes @user.errors[:username], "can't be blank"
  end

  test "username should be unique" do
    @user.save!
    duplicate_user = @user.dup
    duplicate_user.email = "another@example.com"
    assert_not duplicate_user.valid?
    assert_includes duplicate_user.errors[:username], "has already been taken"
  end

  test "username should be case insensitive" do
    @user.username = "TestUser"
    @user.save!
    duplicate_user = User.new(
      email: "another@example.com",
      username: "TESTUSER",
      password: "password123"
    )
    assert_not duplicate_user.valid?
  end

  test "username should be at least 3 characters" do
    @user.username = "ab"
    assert_not @user.valid?
    assert_includes @user.errors[:username], "is too short (minimum is 3 characters)"
  end

  test "username should be at most 15 characters" do
    @user.username = "a" * 16
    assert_not @user.valid?
    assert_includes @user.errors[:username], "is too long (maximum is 15 characters)"
  end

  test "username should only contain alphanumeric characters and underscores" do
    invalid_usernames = ["user-name", "user name", "user@name", "user.name"]
    invalid_usernames.each do |invalid_username|
      @user.username = invalid_username
      assert_not @user.valid?, "#{invalid_username} should be invalid"
      assert_includes @user.errors[:username], "can only contain letters, numbers, and underscores"
    end
  end

  test "username should accept valid usernames" do
    valid_usernames = ["user123", "test_user", "USER", "123user", "u_s_e_r"]
    valid_usernames.each do |valid_username|
      @user.username = valid_username
      assert @user.valid?, "#{valid_username} should be valid"
    end
  end

  test "username should be normalized to lowercase" do
    @user.username = "TestUser"
    @user.save!
    assert_equal "testuser", @user.username
  end

  # Bio validations
  test "bio should allow nil" do
    @user.bio = nil
    assert @user.valid?
  end

  test "bio should allow blank" do
    @user.bio = ""
    assert @user.valid?
  end

  test "bio should be at most 160 characters" do
    @user.bio = "a" * 161
    assert_not @user.valid?
    assert_includes @user.errors[:bio], "is too long (maximum is 160 characters)"
  end

  test "bio should accept valid content" do
    @user.bio = "This is my bio. I love coding!"
    assert @user.valid?
  end

  # Website validations
  test "website should allow nil" do
    @user.website = nil
    assert @user.valid?
  end

  test "website should allow blank" do
    @user.website = ""
    assert @user.valid?
  end

  test "website should be a valid URL" do
    valid_urls = [
      "http://example.com",
      "https://example.com",
      "https://www.example.com",
      "https://example.com/page",
      "https://subdomain.example.com"
    ]

    valid_urls.each do |url|
      @user.website = url
      assert @user.valid?, "#{url} should be valid"
    end
  end

  test "website should reject invalid URLs" do
    invalid_urls = [
      "not a url",
      "example.com",
      "ftp://example.com",
      "javascript:alert('xss')"
    ]

    invalid_urls.each do |url|
      @user.website = url
      assert_not @user.valid?, "#{url} should be invalid"
      assert_includes @user.errors[:website], "must be a valid URL"
    end
  end

  # Location validations
  test "location should allow nil" do
    @user.location = nil
    assert @user.valid?
  end

  test "location should allow blank" do
    @user.location = ""
    assert @user.valid?
  end

  test "location should accept any string" do
    @user.location = "New York, NY"
    assert @user.valid?
  end

  # Like helper methods
  test "liked? should return false when user has not liked the tweet" do
    user = users(:one)
    tweet = tweets(:one)
    Like.where(user: user, tweet: tweet).destroy_all

    assert_not user.liked?(tweet)
  end

  test "liked? should return true when user has liked the tweet" do
    user = users(:one)
    tweet = tweets(:one)
    Like.create!(user: user, tweet: tweet)

    assert user.liked?(tweet)
  end

  test "liked? should handle multiple likes by same user on different tweets" do
    user = users(:one)
    user_two = users(:two)
    tweet_one = tweets(:one)
    tweet_two = Tweet.create!(content: "Another test tweet", user: user_two)

    Like.create!(user: user, tweet: tweet_one)

    assert user.liked?(tweet_one)
    assert_not user.liked?(tweet_two)
  end

  # Like associations
  test "user should have many likes" do
    user = users(:one)
    assert_respond_to user, :likes
  end

  test "likes should be destroyed when user is destroyed" do
    user = users(:one)
    tweet = tweets(:one)
    Like.create!(user: user, tweet: tweet)

    assert_difference "Like.count", -1 do
      user.destroy
    end
  end

  # Associations
  test "user should have many tweets" do
    user = users(:one)
    assert_respond_to user, :tweets
  end

  test "user should have many active_relationships" do
    user = users(:one)
    assert_respond_to user, :active_relationships
  end

  test "user should have many passive_relationships" do
    user = users(:one)
    assert_respond_to user, :passive_relationships
  end

  test "user should have many following" do
    user = users(:one)
    assert_respond_to user, :following
  end

  test "user should have many followers" do
    user = users(:one)
    assert_respond_to user, :followers
  end

  # Cascade deletes
  test "tweets should be destroyed when user is destroyed" do
    user = users(:one)
    tweet_count = user.tweets.count
    assert tweet_count > 0, "User should have tweets for this test"

    assert_difference "Tweet.count", -tweet_count do
      user.destroy
    end
  end

  test "active_relationships should be destroyed when user is destroyed" do
    user = users(:one)
    other_user = users(:two)
    Relationship.delete_all
    user.follow(other_user)

    assert_difference "Relationship.count", -1 do
      user.destroy
    end
  end

  test "passive_relationships should be destroyed when user is destroyed" do
    user = users(:one)
    other_user = users(:two)
    Relationship.delete_all
    other_user.follow(user)

    assert_difference "Relationship.count", -1 do
      user.destroy
    end
  end

  # Email validations (from Devise)
  test "should require email" do
    @user.email = nil
    assert_not @user.valid?
  end

  test "email should be unique" do
    @user.save!
    duplicate_user = @user.dup
    duplicate_user.username = "anotheruser"
    assert_not duplicate_user.valid?
  end

  test "email should accept valid formats" do
    valid_emails = %w[user@example.com USER@foo.COM A_US-ER@foo.bar.org first.last@foo.jp alice+bob@baz.cn]
    valid_emails.each do |valid_email|
      @user.email = valid_email
      assert @user.valid?, "#{valid_email.inspect} should be valid"
    end
  end

  # Edge cases
  test "should handle empty bio gracefully" do
    @user.bio = ""
    assert @user.valid?
  end

  test "should handle nil bio gracefully" do
    @user.bio = nil
    assert @user.valid?
  end

  test "should handle special characters in bio" do
    @user.bio = "Hello! 👋 I love coding 💻 and coffee ☕"
    assert @user.valid?
  end

  test "should reject username with special characters" do
    invalid_usernames = ["user!", "user@name", "user#tag", "user$money", "user%percent"]
    invalid_usernames.each do |invalid_username|
      @user.username = invalid_username
      assert_not @user.valid?, "#{invalid_username} should be invalid"
    end
  end

  test "should handle exactly 3 character username" do
    @user.username = "abc"
    assert @user.valid?
  end

  test "should handle exactly 15 character username" do
    @user.username = "a" * 15
    assert @user.valid?
  end

  test "should handle exactly 160 character bio" do
    @user.bio = "a" * 160
    assert @user.valid?
  end

  # Follow/Unfollow edge cases
  test "should not create duplicate follows" do
    user = users(:one)
    other_user = users(:two)
    Relationship.delete_all

    user.follow(other_user)
    initial_count = user.following.count

    # Attempting to follow again should not raise error but also not create duplicate
    begin
      user.follow(other_user)
    rescue ActiveRecord::RecordInvalid
      # Expected - duplicate relationship
    end
    user.reload
    assert_equal initial_count, user.following.count
  end

  test "unfollow should be idempotent" do
    user = users(:one)
    other_user = users(:two)
    Relationship.delete_all

    user.follow(other_user)
    user.unfollow(other_user)
    user.unfollow(other_user) # Should not raise error

    assert_not user.following?(other_user)
  end

  test "user can follow multiple users" do
    user = users(:one)
    Relationship.delete_all

    user_two = users(:two)
    user_three = User.create!(
      email: "user_three@example.com",
      username: "userthree",
      password: "password123"
    )

    user.follow(user_two)
    user.follow(user_three)

    assert_equal 2, user.following.count
    assert user.following?(user_two)
    assert user.following?(user_three)
  end

  test "user can be followed by multiple users" do
    target_user = users(:one)
    Relationship.delete_all

    user_two = users(:two)
    user_three = User.create!(
      email: "user_three@example.com",
      username: "userthree",
      password: "password123"
    )

    user_two.follow(target_user)
    user_three.follow(target_user)

    assert_equal 2, target_user.followers.count
    assert_includes target_user.followers, user_two
    assert_includes target_user.followers, user_three
  end

  # Website URL edge cases
  test "should accept various valid URL formats" do
    valid_urls = [
      "https://example.com",
      "http://example.com",
      "https://www.example.com",
      "https://subdomain.example.com",
      "https://example.com/path",
      "https://example.com/path?query=value",
      "https://example.com:8080"
    ]

    valid_urls.each do |url|
      @user.website = url
      assert @user.valid?, "#{url} should be valid"
    end
  end

  test "should reject URLs with invalid schemes" do
    invalid_urls = [
      "ftp://example.com",
      "file:///path/to/file",
      "javascript:alert('xss')",
      "data:text/html,<script>alert('xss')</script>"
    ]

    invalid_urls.each do |url|
      @user.website = url
      assert_not @user.valid?, "#{url} should be invalid"
    end
  end
end
