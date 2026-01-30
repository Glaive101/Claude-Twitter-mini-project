require "test_helper"

class LikeUnlikeTurboStreamTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user = users(:one)
    @tweet = tweets(:one)
    # Clear any existing likes
    Like.delete_all
    @tweet.update_column(:likes_count, 0)
  end

  # Turbo Stream response tests
  test "like action returns turbo_stream response" do
    sign_in @user

    post likes_path(tweet_id: @tweet.id), as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "turbo-stream"
    assert_includes response.body, "like_button_#{@tweet.id}"
  end

  test "unlike action returns turbo_stream response" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    delete like_path(like), as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_includes response.body, "turbo-stream"
    assert_includes response.body, "like_button_#{@tweet.id}"
  end

  test "turbo_stream response includes replace action" do
    sign_in @user

    post likes_path(tweet_id: @tweet.id), as: :turbo_stream

    assert_includes response.body, 'action="replace"'
    assert_includes response.body, "target=\"like_button_#{@tweet.id}\""
  end

  # Complete workflow tests
  test "like and unlike complete cycle with turbo_stream" do
    sign_in @user

    # Verify initial state
    assert_not @user.liked?(@tweet)
    assert_equal 0, @tweet.likes_count

    # Like the tweet via turbo_stream
    assert_difference "Like.count", 1 do
      post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    end

    @user.reload
    @tweet.reload
    assert @user.liked?(@tweet), "User should have liked the tweet"
    assert_equal 1, @tweet.likes_count, "Tweet likes_count should be 1"

    # Unlike the tweet via turbo_stream
    like = @user.likes.find_by(tweet: @tweet)
    assert_not_nil like, "Like should exist"

    assert_difference "Like.count", -1 do
      delete like_path(like), as: :turbo_stream
    end

    @user.reload
    @tweet.reload
    assert_not @user.liked?(@tweet), "User should not have liked the tweet"
    assert_equal 0, @tweet.likes_count, "Tweet likes_count should be 0"
  end

  test "multiple like and unlike cycles work correctly with turbo_stream" do
    sign_in @user

    # Cycle 1: Like
    post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    @user.reload
    @tweet.reload
    assert @user.liked?(@tweet)
    assert_equal 1, @tweet.likes_count

    # Cycle 1: Unlike
    like = @user.likes.find_by(tweet: @tweet)
    delete like_path(like), as: :turbo_stream
    @user.reload
    @tweet.reload
    assert_not @user.liked?(@tweet)
    assert_equal 0, @tweet.likes_count

    # Cycle 2: Like again
    post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    @user.reload
    @tweet.reload
    assert @user.liked?(@tweet)
    assert_equal 1, @tweet.likes_count

    # Cycle 2: Unlike again
    like = @user.likes.find_by(tweet: @tweet)
    delete like_path(like), as: :turbo_stream
    @user.reload
    @tweet.reload
    assert_not @user.liked?(@tweet)
    assert_equal 0, @tweet.likes_count
  end

  # Counter cache tests
  test "like increments tweet likes_count via turbo_stream" do
    sign_in @user
    @tweet.update_column(:likes_count, 0)

    assert_difference "@tweet.reload.likes_count", 1 do
      post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    end
  end

  test "unlike decrements tweet likes_count via turbo_stream" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)
    @tweet.reload

    assert_difference "@tweet.reload.likes_count", -1 do
      delete like_path(like), as: :turbo_stream
    end
  end

  # Multiple users liking the same tweet
  test "multiple users can like the same tweet via turbo_stream" do
    user_two = users(:two)
    sign_in @user

    # User one likes
    post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    @tweet.reload
    assert_equal 1, @tweet.likes_count

    sign_out @user
    sign_in user_two

    # User two likes
    post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    @tweet.reload
    assert_equal 2, @tweet.likes_count

    # Both users should have liked the tweet
    assert @user.liked?(@tweet)
    assert user_two.liked?(@tweet)
  end

  test "one user unliking does not affect other users' likes via turbo_stream" do
    user_two = users(:two)
    Like.create!(user: @user, tweet: @tweet)
    Like.create!(user: user_two, tweet: @tweet)
    @tweet.reload
    assert_equal 2, @tweet.likes_count

    sign_in @user
    like = @user.likes.find_by(tweet: @tweet)

    delete like_path(like), as: :turbo_stream

    @tweet.reload
    assert_equal 1, @tweet.likes_count
    assert_not @user.liked?(@tweet)
    assert user_two.liked?(@tweet)
  end

  # Routing tests
  test "like_path generates correct URL for POST" do
    path = likes_path

    assert_equal "/likes", path
  end

  test "unlike uses correct DELETE route" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    path = like_path(like)

    assert_equal "/likes/#{like.id}", path
    assert_match %r{^/likes/\d+$}, path
  end

  # Error handling with turbo_stream
  test "duplicate like does not create new record via turbo_stream" do
    sign_in @user
    Like.create!(user: @user, tweet: @tweet)

    assert_no_difference "Like.count" do
      post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    end

    # Should still respond with unprocessable_entity
    assert_response :unprocessable_entity
  end

  test "invalid tweet_id returns not_found via turbo_stream" do
    sign_in @user

    post likes_path(tweet_id: 999999), as: :turbo_stream

    assert_response :not_found
  end

  test "invalid like_id for destroy returns not_found via turbo_stream" do
    sign_in @user

    delete like_path(id: 999999), as: :turbo_stream

    assert_response :not_found
  end

  # Authentication tests with turbo_stream
  test "unauthenticated like request redirects to sign in" do
    assert_no_difference "Like.count" do
      post likes_path(tweet_id: @tweet.id), as: :turbo_stream
    end

    assert_redirected_to new_user_session_path
  end

  test "unauthenticated unlike request redirects to sign in" do
    like = Like.create!(user: @user, tweet: @tweet)

    assert_no_difference "Like.count" do
      delete like_path(like), as: :turbo_stream
    end

    assert_redirected_to new_user_session_path
  end

  # Turbo frame target consistency
  test "like turbo_stream targets correct turbo frame" do
    sign_in @user

    post likes_path(tweet_id: @tweet.id), as: :turbo_stream

    # Should target the specific tweet's like button frame
    assert_includes response.body, "like_button_#{@tweet.id}"

    # Should not affect other tweets' frames
    other_tweet = Tweet.create!(content: "Another tweet", user: @user)
    assert_not_includes response.body, "like_button_#{other_tweet.id}"
  end

  test "unlike turbo_stream targets correct turbo frame" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    delete like_path(like), as: :turbo_stream

    # Should target the specific tweet's like button frame
    assert_includes response.body, "like_button_#{@tweet.id}"

    # Should not affect other tweets' frames
    other_tweet = Tweet.create!(content: "Another tweet", user: @user)
    assert_not_includes response.body, "like_button_#{other_tweet.id}"
  end

  # User isolation tests
  test "user can only destroy their own likes" do
    user_two = users(:two)
    like = Like.create!(user: @user, tweet: @tweet)

    sign_in user_two

    assert_no_difference "Like.count" do
      delete like_path(like), as: :turbo_stream
    end

    assert_response :not_found
  end

  test "user can like their own tweet" do
    sign_in @user
    own_tweet = Tweet.create!(content: "My own tweet", user: @user)

    assert_difference "Like.count", 1 do
      post likes_path(tweet_id: own_tweet.id), as: :turbo_stream
    end

    assert @user.liked?(own_tweet)
  end
end
