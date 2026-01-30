# frozen_string_literal: true

require "test_helper"

class HashtagTest < ActiveSupport::TestCase
  test "should be valid with a name" do
    hashtag = Hashtag.new(name: "validhashtag123")
    assert hashtag.valid?
  end

  test "should require a name" do
    hashtag = Hashtag.new(name: nil)
    assert_not hashtag.valid?
    assert_includes hashtag.errors[:name], "can't be blank"
  end

  test "should normalize name to lowercase" do
    hashtag = Hashtag.create(name: "RubyOnRails")
    assert_equal "rubyonrails", hashtag.name
  end

  test "should enforce unique names case-insensitively" do
    Hashtag.create(name: "ruby")
    duplicate = Hashtag.new(name: "RUBY")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "should only allow alphanumeric characters and underscores" do
    valid_hashtag = Hashtag.new(name: "ruby_on_rails2024")
    assert valid_hashtag.valid?

    invalid_hashtag = Hashtag.new(name: "ruby-on-rails")
    assert_not invalid_hashtag.valid?
  end

  test "should have many tweets through tweet_hashtags" do
    hashtag = Hashtag.create(name: "test_hashtag")
    assert_respond_to hashtag, :tweets
  end

  test "should destroy associated tweet_hashtags when destroyed" do
    hashtag = Hashtag.create(name: "destroy_test")
    tweet = tweets(:one)
    hashtag.tweets << tweet

    assert_difference "TweetHashtag.count", -1 do
      hashtag.destroy
    end
  end

  # Edge cases for name validation
  test "should reject names with only numbers" do
    hashtag = Hashtag.new(name: "12345")
    assert_not hashtag.valid?
  end

  test "should accept names with numbers and letters" do
    hashtag = Hashtag.new(name: "ruby2024")
    assert hashtag.valid?
  end

  test "should accept names with underscores" do
    hashtag = Hashtag.new(name: "ruby_on_rails")
    assert hashtag.valid?
  end

  test "should reject names with hyphens" do
    hashtag = Hashtag.new(name: "ruby-on-rails")
    assert_not hashtag.valid?
  end

  test "should reject names with spaces" do
    hashtag = Hashtag.new(name: "ruby on rails")
    assert_not hashtag.valid?
  end

  test "should reject names with special characters" do
    invalid_names = ["#ruby", "@ruby", "ruby!", "ruby?", "ruby.", "ruby,"]
    invalid_names.each do |invalid_name|
      hashtag = Hashtag.new(name: invalid_name)
      assert_not hashtag.valid?, "#{invalid_name} should be invalid"
    end
  end

  test "should accept names starting with letter" do
    hashtag = Hashtag.new(name: "r123")
    assert hashtag.valid?
  end

  test "should accept names starting with uppercase letter and normalize" do
    unique_name = "Upper#{rand(10000)}"
    hashtag = Hashtag.new(name: unique_name)
    assert hashtag.valid?
    hashtag.save!
    assert_equal unique_name.downcase, hashtag.name
  end

  # Normalization tests
  test "should strip whitespace from name" do
    hashtag = Hashtag.create(name: "  ruby  ")
    assert_equal "ruby", hashtag.name
  end

  test "should handle nil name gracefully" do
    hashtag = Hashtag.new(name: nil)
    assert_not hashtag.valid?
    assert_includes hashtag.errors[:name], "can't be blank"
  end

  test "should handle empty string name" do
    hashtag = Hashtag.new(name: "")
    assert_not hashtag.valid?
    assert_includes hashtag.errors[:name], "can't be blank"
  end

  # Multiple tweets with same hashtag
  test "should allow hashtag to be associated with multiple tweets" do
    unique_name = "popular#{rand(10000)}"
    hashtag = Hashtag.create!(name: unique_name)
    user = users(:one)

    tweet1 = Tweet.create!(user: user, content: "First tweet for testing")
    tweet2 = Tweet.create!(user: user, content: "Second tweet for testing")

    # Manual association for testing
    TweetHashtag.create!(tweet: tweet1, hashtag: hashtag)
    TweetHashtag.create!(tweet: tweet2, hashtag: hashtag)

    hashtag.reload
    assert_equal 2, hashtag.tweets.count
    assert_includes hashtag.tweets, tweet1
    assert_includes hashtag.tweets, tweet2
  end

  # Case sensitivity tests
  test "should find hashtag case-insensitively" do
    unique_name = "findtest#{rand(10000)}"
    Hashtag.create!(name: unique_name)
    found = Hashtag.find_by(name: unique_name.upcase)
    assert_nil found # Because normalization makes it lowercase

    found = Hashtag.find_by(name: unique_name.downcase)
    assert_not_nil found
  end

  test "should prevent duplicate hashtags with different cases" do
    unique_name = "duptest#{rand(10000)}"
    Hashtag.create!(name: unique_name)
    duplicate = Hashtag.new(name: unique_name.upcase)
    assert_not duplicate.valid?
  end

  # Association tests
  test "should have many tweet_hashtags" do
    hashtag = Hashtag.create!(name: "test")
    assert_respond_to hashtag, :tweet_hashtags
  end

  test "should have many tweets" do
    hashtag = Hashtag.create!(name: "test")
    assert_respond_to hashtag, :tweets
  end

  # Deletion impact
  test "deleting hashtag should not delete associated tweets" do
    unique_name = "temporary#{rand(10000)}"
    hashtag = Hashtag.create!(name: unique_name)
    user = users(:one)
    tweet = Tweet.create!(user: user, content: "Tweet with hashtag for testing")
    TweetHashtag.create!(tweet: tweet, hashtag: hashtag)

    assert_no_difference "Tweet.count" do
      hashtag.destroy
    end

    assert Tweet.exists?(tweet.id)
  end

  # Boundary tests
  test "should accept single character name with letter" do
    hashtag = Hashtag.new(name: "a")
    assert hashtag.valid?
  end

  test "should accept very long name" do
    hashtag = Hashtag.new(name: "a" * 100)
    assert hashtag.valid?
  end

  # Mixed content tests
  test "should accept name with all uppercase letters" do
    unique_name = "UPPERTEST#{rand(10000)}"
    hashtag = Hashtag.create!(name: unique_name)
    assert_equal unique_name.downcase, hashtag.name
  end

  test "should accept name with mixed case" do
    unique_name = "MixedCase#{rand(10000)}"
    hashtag = Hashtag.create!(name: unique_name)
    assert_equal unique_name.downcase, hashtag.name
  end

  test "should accept name with underscores and numbers" do
    hashtag = Hashtag.new(name: "ruby_2024_rails_7")
    assert hashtag.valid?
  end
end
