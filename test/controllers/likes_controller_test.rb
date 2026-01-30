require "test_helper"

class LikesControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    # Clear any existing likes from fixtures
    Like.delete_all
    @user = users(:one)
    @tweet = tweets(:one)
    @tweet.update_column(:likes_count, 0)
  end

  # Authentication tests
  test "should require authentication for create" do
    assert_no_difference "Like.count" do
      post likes_path, params: { tweet_id: @tweet.id }
    end
    assert_redirected_to new_user_session_path
  end

  test "should require authentication for destroy" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)
    sign_out @user

    assert_no_difference "Like.count" do
      delete like_path(like)
    end
    assert_redirected_to new_user_session_path
  end

  # Create action tests
  test "should create like when authenticated" do
    sign_in @user

    assert_difference "Like.count", 1 do
      post likes_path, params: { tweet_id: @tweet.id }
    end
  end

  test "should like tweet" do
    sign_in @user
    Like.where(user: @user, tweet: @tweet).destroy_all
    assert_not @user.liked?(@tweet)

    post likes_path, params: { tweet_id: @tweet.id }

    @user.reload
    assert @user.liked?(@tweet)
  end

  test "should increment tweet likes_count" do
    sign_in @user
    @tweet.update_column(:likes_count, 0)

    assert_difference "@tweet.reload.likes_count", 1 do
      post likes_path, params: { tweet_id: @tweet.id }
    end
  end

  test "should not create duplicate like" do
    sign_in @user
    Like.create!(user: @user, tweet: @tweet)

    assert_no_difference "Like.count" do
      post likes_path, params: { tweet_id: @tweet.id }
    end
  end

  test "should respond with turbo_stream for create" do
    sign_in @user

    post likes_path, params: { tweet_id: @tweet.id }, as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should respond with html for create when not turbo" do
    sign_in @user

    post likes_path, params: { tweet_id: @tweet.id }

    assert_redirected_to @tweet
    follow_redirect!
    assert_equal "Tweet liked successfully.", flash[:notice]
  end

  test "should handle invalid tweet_id for create" do
    sign_in @user

    post likes_path, params: { tweet_id: 999999 }

    assert_redirected_to root_path
    follow_redirect!
    assert_equal "Tweet not found.", flash[:alert]
  end

  # Destroy action tests
  test "should destroy like when authenticated" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    assert_difference "Like.count", -1 do
      delete like_path(like)
    end
  end

  test "should unlike tweet" do
    sign_in @user
    Like.create!(user: @user, tweet: @tweet)
    assert @user.liked?(@tweet)

    like = @user.likes.find_by(tweet: @tweet)
    delete like_path(like)

    @user.reload
    assert_not @user.liked?(@tweet)
  end

  test "should decrement tweet likes_count" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)
    @tweet.reload

    assert_difference "@tweet.reload.likes_count", -1 do
      delete like_path(like)
    end
  end

  test "should respond with turbo_stream for destroy" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    delete like_path(like), as: :turbo_stream

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should respond with html for destroy when not turbo" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    delete like_path(like)

    assert_redirected_to @tweet
    follow_redirect!
    assert_equal "Tweet unliked successfully.", flash[:notice]
  end

  test "should not allow user to destroy another user's like" do
    other_user = users(:two)
    sign_in other_user
    like = Like.create!(user: @user, tweet: @tweet)

    assert_no_difference "Like.count" do
      delete like_path(like)
    end
  end

  test "should handle invalid like_id for destroy" do
    sign_in @user

    delete like_path(id: 999999)

    assert_redirected_to root_path
    follow_redirect!
    assert_equal "Like not found.", flash[:alert]
  end

  # Integration test - full workflow
  test "should handle complete like and unlike workflow" do
    sign_in @user

    # Clear any existing likes from fixtures
    Like.where(user: @user, tweet: @tweet).destroy_all
    @tweet.update_column(:likes_count, 0)

    # Initially not liked
    assert_not @user.liked?(@tweet)
    assert_equal 0, @tweet.likes_count

    # Like tweet
    post likes_path, params: { tweet_id: @tweet.id }
    @user.reload
    @tweet.reload
    assert @user.liked?(@tweet)
    assert_equal 1, @tweet.likes_count

    # Unlike tweet
    like = @user.likes.find_by(tweet: @tweet)
    delete like_path(like)
    @user.reload
    @tweet.reload
    assert_not @user.liked?(@tweet)
    assert_equal 0, @tweet.likes_count
  end

  # Turbo Stream response content tests
  test "create should set @tweet for turbo stream template" do
    sign_in @user

    post likes_path, params: { tweet_id: @tweet.id }, as: :turbo_stream

    assert_not_nil assigns(:tweet)
    assert_equal @tweet, assigns(:tweet)
  end

  test "destroy should set @tweet for turbo stream template" do
    sign_in @user
    like = Like.create!(user: @user, tweet: @tweet)

    delete like_path(like), as: :turbo_stream

    assert_not_nil assigns(:tweet)
    assert_equal @tweet, assigns(:tweet)
  end
end
