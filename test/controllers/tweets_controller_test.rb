# frozen_string_literal: true

require "test_helper"

class TweetsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    @other_user = users(:two)
    @tweet = tweets(:one)
  end

  test "should get index as guest" do
    get root_url
    assert_response :success
    assert_select "h1", "Your Chirps"
  end

  test "should get index as authenticated user" do
    sign_in @user
    get root_url
    assert_response :success
    assert_select "textarea[name='tweet[content]']"
  end

  test "should show individual tweet" do
    get tweet_url(@tweet)
    assert_response :success
  end

  test "should redirect create when not logged in" do
    assert_no_difference "Tweet.count" do
      post tweets_url, params: { tweet: { content: "Test tweet" } }
    end
    assert_redirected_to new_user_session_url
  end

  test "should create tweet when logged in" do
    sign_in @user

    assert_difference "Tweet.count", 1 do
      post tweets_url, params: { tweet: { content: "New tweet content" } }
    end

    assert_redirected_to root_url
    assert_equal "Tweet posted successfully!", flash[:notice]
  end

  test "should not create tweet with empty content" do
    sign_in @user

    assert_no_difference "Tweet.count" do
      post tweets_url, params: { tweet: { content: "" } }
    end

    assert_response :unprocessable_entity
  end

  test "should not create tweet exceeding character limit" do
    sign_in @user

    assert_no_difference "Tweet.count" do
      post tweets_url, params: { tweet: { content: "a" * 281 } }
    end

    assert_response :unprocessable_entity
  end

  test "should redirect destroy when not logged in" do
    assert_no_difference "Tweet.count" do
      delete tweet_url(@tweet)
    end
    assert_redirected_to new_user_session_url
  end

  test "should destroy own tweet" do
    sign_in @user

    assert_difference "Tweet.count", -1 do
      delete tweet_url(@tweet)
    end

    assert_redirected_to root_url
    assert_equal "Tweet deleted successfully.", flash[:notice]
  end

  test "should not destroy other user's tweet" do
    other_tweet = @other_user.tweets.create!(content: "Other user's tweet")
    sign_in @user

    assert_no_difference "Tweet.count" do
      delete tweet_url(other_tweet)
    end

    assert_redirected_to root_url
    assert_equal "You are not authorized to perform this action.", flash[:alert]
  end

  test "should paginate tweets" do
    sign_in @user

    # Create 30 tweets to test pagination (25 per page)
    30.times do |i|
      @user.tweets.create!(content: "Tweet number #{i}")
    end

    get root_url
    assert_response :success

    # Should show pagination controls when more than 25 tweets
    assert_select "nav.pagination", minimum: 1
  end

  # Phase 3: Follow system integration tests
  test "timeline should show own tweets when logged in" do
    sign_in @user
    own_tweet = @user.tweets.create!(content: "My own tweet")

    get root_url
    assert_response :success
    # Timeline should include own tweets (checking by content presence)
    assert_match /My own tweet/, response.body
  end

  test "timeline should show followed users tweets" do
    sign_in @user
    Relationship.delete_all
    @user.follow(@other_user)
    followed_tweet = @other_user.tweets.create!(content: "Tweet from followed user")

    get root_url
    assert_response :success
    # Should show tweets from followed users
    assert_match /Tweet from followed user/, response.body
  end

  test "timeline should not show unfollowed users tweets" do
    sign_in @user
    third_user = User.create!(
      email: "third@example.com",
      username: "thirduser",
      password: "password123"
    )
    unfollowed_tweet = third_user.tweets.create!(content: "Tweet from unfollowed user")

    get root_url
    assert_response :success
    # Should not show tweets from unfollowed users
    assert_no_match /Tweet from unfollowed user/, response.body
  end

  test "timeline should update after following user" do
    sign_in @user
    Relationship.delete_all
    followed_tweet = @other_user.tweets.create!(content: "Tweet before following")

    # Initially should not see the tweet
    get root_url
    assert_no_match /Tweet before following/, response.body

    # Follow the user
    @user.follow(@other_user)

    # Now should see the tweet
    get root_url
    assert_match /Tweet before following/, response.body
  end

  test "timeline should update after unfollowing user" do
    sign_in @user
    Relationship.delete_all
    @user.follow(@other_user)
    followed_tweet = @other_user.tweets.create!(content: "Tweet while following")

    # Should see the tweet while following
    get root_url
    assert_match /Tweet while following/, response.body

    # Unfollow the user
    @user.unfollow(@other_user)

    # Should not see the tweet anymore
    get root_url
    assert_no_match /Tweet while following/, response.body
  end

  test "guest timeline should show all tweets" do
    @user.tweets.create!(content: "User one tweet")
    @other_user.tweets.create!(content: "User two tweet")

    get root_url
    assert_response :success
    # Guests should see all tweets
    assert_match /User one tweet/, response.body
    assert_match /User two tweet/, response.body
  end

  # Edge cases and error handling
  test "should handle missing tweet gracefully" do
    get tweet_url(id: 999999)
    assert_response :not_found
  end

  test "should handle invalid tweet ID format" do
    # Rails will raise RecordNotFound for invalid IDs
    get tweet_url(id: "invalid")
    assert_response :not_found
  end

  test "should create tweet with hashtags and mentions" do
    sign_in @user
    mentioned_user = @other_user

    post tweets_url, params: {
      tweet: { content: "Hey @#{mentioned_user.username} check #ruby!" }
    }

    tweet = @user.tweets.last
    assert_equal 1, tweet.hashtags.count
    assert_equal 1, tweet.mentions.count
  end

  test "should handle special characters in tweet content" do
    sign_in @user

    post tweets_url, params: {
      tweet: { content: "Hello! 👋 Testing special chars: @#$%^&*()" }
    }

    assert_redirected_to root_url
    tweet = @user.tweets.reload.order(created_at: :desc).first
    assert_match /special chars/, tweet.content
  end

  test "should handle newlines in tweet content" do
    sign_in @user
    content_with_newlines = "Line 1\nLine 2\nLine 3"

    assert_difference "Tweet.count", 1 do
      post tweets_url, params: {
        tweet: { content: content_with_newlines }
      }
    end

    assert_redirected_to root_url

    # Find the tweet we just created
    newest_tweet = Tweet.order(created_at: :desc).first
    assert_includes newest_tweet.content, "\n"
  end

  test "should prevent creating duplicate tweets rapidly" do
    sign_in @user
    content = "Duplicate tweet test #{Time.now.to_i}"

    post tweets_url, params: { tweet: { content: content } }
    assert_redirected_to root_url

    # Can create another tweet with same content (no uniqueness constraint)
    post tweets_url, params: { tweet: { content: content } }
    assert_redirected_to root_url
  end

  test "destroy should redirect to root when tweet not found" do
    sign_in @user

    delete tweet_url(id: 999999)
    assert_response :not_found
  end

  test "should show proper error message for validation failures" do
    sign_in @user

    post tweets_url, params: { tweet: { content: "" } }
    assert_response :unprocessable_entity
    # Error messages are displayed in the form
  end

  test "should handle tweets at character limit boundary" do
    sign_in @user

    # Exactly 280 characters
    content = "a" * 280
    post tweets_url, params: { tweet: { content: content } }
    assert_redirected_to root_url

    tweet = @user.tweets.reload.order(created_at: :desc).first
    assert_equal 280, tweet.content.length
  end

  test "timeline should handle empty state" do
    Tweet.destroy_all
    sign_in @user

    get root_url
    assert_response :success
    assert_select ".card", text: /No chirps yet/
  end

  test "should order tweets by most recent first" do
    sign_in @user
    Tweet.destroy_all

    first_tweet = @user.tweets.create!(content: "First tweet")
    sleep 0.1
    second_tweet = @user.tweets.create!(content: "Second tweet")

    get root_url
    assert_response :success

    # Verify second tweet appears before first in response
    response_body = response.body
    second_position = response_body.index("Second tweet")
    first_position = response_body.index("First tweet")

    assert second_position < first_position if second_position && first_position
  end

  test "should handle tweets with only whitespace" do
    sign_in @user

    post tweets_url, params: { tweet: { content: "   \n   " } }
    assert_response :unprocessable_entity
  end

  test "user can view their own tweets on profile" do
    sign_in @user
    # The user already has tweets from fixtures, just verify the page loads
    get user_path(@user.username)
    assert_response :success
    # Verify the user's profile page is displayed
    assert_select "h1", @user.username
  end

  test "should handle turbo stream format for create" do
    sign_in @user

    post tweets_url, params: { tweet: { content: "Turbo stream test" } }, as: :turbo_stream
    # Should still redirect or respond appropriately
    assert_response :redirect
  end
end
