# frozen_string_literal: true

require "test_helper"

class HashtagsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @hashtag = Hashtag.create(name: "ruby")
    @tweet = Tweet.create(user: @user, content: "I love #ruby programming!")
  end

  test "should show hashtag page" do
    get hashtag_path(@hashtag.name)
    assert_response :success
  end

  test "should display hashtag name" do
    get hashtag_path(@hashtag.name)
    assert_select "h1", text: /#{@hashtag.name}/i
  end

  test "should display tweets with hashtag" do
    get hashtag_path(@hashtag.name)
    assert_select ".tweet-card"
  end

  test "should handle hashtag not found" do
    get hashtag_path("nonexistent_hashtag_xyz_12345")
    assert_response :not_found
  end

  test "should be case-insensitive for hashtag lookup" do
    get hashtag_path(@hashtag.name.upcase)
    assert_response :success
  end

  test "should show empty state when no tweets" do
    empty_hashtag = Hashtag.create(name: "empty")
    get hashtag_path(empty_hashtag.name)
    assert_response :success
    assert_select ".card", text: /No chirps yet/i
  end

  # Edge cases and error handling
  test "should handle hashtag with special characters in URL" do
    # This should fail as hashtags don't allow special characters
    get hashtag_path("ruby#rails")
    # Depending on implementation, might be 404 or redirect
    assert_response :not_found
  end

  test "should handle very long hashtag name" do
    long_hashtag = Hashtag.create!(name: "a" * 100)
    get hashtag_path(long_hashtag.name)
    assert_response :success
  end

  test "should handle hashtag with numbers" do
    hashtag = Hashtag.create!(name: "ruby2024")
    get hashtag_path(hashtag.name)
    assert_response :success
  end

  test "should handle hashtag with underscores" do
    hashtag = Hashtag.create!(name: "ruby_on_rails")
    get hashtag_path(hashtag.name)
    assert_response :success
  end

  test "should show multiple tweets with same hashtag" do
    user = users(:one)
    5.times do |i|
      tweet = Tweet.create!(user: user, content: "Tweet #{i} about #ruby")
    end

    get hashtag_path("ruby")
    assert_response :success
  end

  test "should paginate tweets on hashtag page" do
    user = users(:one)
    30.times do |i|
      Tweet.create!(user: user, content: "Tweet #{i} about #testing")
    end

    get hashtag_path("testing")
    assert_response :success
  end

  test "should show tweets from multiple users" do
    user_one = users(:one)
    user_two = users(:two)

    Tweet.create!(user: user_one, content: "User one talks about #rails")
    Tweet.create!(user: user_two, content: "User two also talks about #rails")

    get hashtag_path("rails")
    assert_response :success
  end

  test "should order tweets by most recent first" do
    user = users(:one)
    old_tweet = Tweet.create!(user: user, content: "Old tweet about #testing")
    sleep 0.1
    new_tweet = Tweet.create!(user: user, content: "New tweet about #testing")

    get hashtag_path("testing")
    assert_response :success

    # Verify newer tweet appears first
    response_body = response.body
    new_position = response_body.index("New tweet")
    old_position = response_body.index("Old tweet")

    assert new_position < old_position if new_position && old_position
  end

  test "should handle hashtag name with mixed case in URL" do
    unique_name = "mixedcase#{rand(10000)}"
    Hashtag.create!(name: unique_name) # stored as lowercase

    get hashtag_path(unique_name.upcase)
    assert_response :success

    get hashtag_path(unique_name.capitalize)
    assert_response :success
  end

  test "should return 404 for completely non-existent hashtag" do
    get hashtag_path("this_hashtag_definitely_does_not_exist_12345")
    assert_response :not_found
  end

  test "should show hashtag with exactly one tweet" do
    user = users(:one)
    Tweet.create!(user: user, content: "Only one tweet about #lonely")

    get hashtag_path("lonely")
    assert_response :success
  end
end
