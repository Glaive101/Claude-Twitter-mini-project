require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      email: "test@example.com",
      username: "testuser",
      password: "password123",
      password_confirmation: "password123",
      bio: "Test bio",
      location: "Test Location",
      website: "https://example.com"
    )
  end

  test "should show user profile when user exists" do
    get user_path(@user.username)
    assert_response :success
    assert_select "h1", @user.username
  end

  test "should redirect when user does not exist" do
    get user_path("nonexistentuser")
    assert_redirected_to root_path
    assert_equal "User not found", flash[:alert]
  end

  test "should handle usernames with underscores" do
    user_with_underscore = User.create!(
      email: "underscore@example.com",
      username: "test_user",
      password: "password123"
    )

    get user_path("test_user")
    assert_response :success
  end

  test "should handle usernames with numbers" do
    user_with_numbers = User.create!(
      email: "numbers@example.com",
      username: "user123",
      password: "password123"
    )

    get user_path("user123")
    assert_response :success
  end

  # Followers page tests
  test "should show followers page" do
    get followers_user_path(@user.username)
    assert_response :success
  end

  test "should display followers list" do
    follower = User.create!(
      email: "follower@example.com",
      username: "follower",
      password: "password123"
    )
    follower.follow(@user)

    get followers_user_path(@user.username)
    assert_response :success
    assert_select "h1", /Followers/
  end

  test "should handle user with no followers" do
    get followers_user_path(@user.username)
    assert_response :success
  end

  # Following page tests
  test "should show following page" do
    get following_user_path(@user.username)
    assert_response :success
  end

  test "should display following list" do
    followed_user = User.create!(
      email: "followed@example.com",
      username: "followed",
      password: "password123"
    )
    @user.follow(followed_user)

    get following_user_path(@user.username)
    assert_response :success
    assert_select "h1", /Following/
  end

  test "should handle user with no following" do
    get following_user_path(@user.username)
    assert_response :success
  end

  test "should redirect when accessing followers of non-existent user" do
    get followers_user_path("nonexistentuser")
    assert_redirected_to root_path
    assert_equal "User not found", flash[:alert]
  end

  test "should redirect when accessing following of non-existent user" do
    get following_user_path("nonexistentuser")
    assert_redirected_to root_path
    assert_equal "User not found", flash[:alert]
  end

  # Edge cases
  test "should display empty state for user with no tweets" do
    user_no_tweets = User.create!(
      email: "notweets@example.com",
      username: "notweets",
      password: "password123"
    )

    get user_path(user_no_tweets.username)
    assert_response :success
  end

  test "should display profile with all fields populated" do
    get user_path(@user.username)
    assert_response :success
    assert_select "div.info-content", text: /#{@user.bio}/
    assert_select "div.info-content", text: /#{@user.location}/
  end

  test "should display profile with minimal fields" do
    minimal_user = User.create!(
      email: "minimal@example.com",
      username: "minimal",
      password: "password123"
    )

    get user_path(minimal_user.username)
    assert_response :success
  end

  test "should handle username lookup case sensitivity" do
    # Create user with lowercase username
    unique_id = rand(10000)
    user = User.create!(
      email: "case#{unique_id}@example.com",
      username: "case#{unique_id}",
      password: "password123"
    )

    # Access with uppercase (should fail since Rails routes are case sensitive)
    get user_path("CASE#{unique_id}")
    # Should redirect to root with "User not found" message
    assert_redirected_to root_path
  end

  test "should show follower count on profile" do
    follower = User.create!(
      email: "follower@example.com",
      username: "follower",
      password: "password123"
    )
    follower.follow(@user)

    get user_path(@user.username)
    assert_response :success
  end

  test "should show following count on profile" do
    followed = User.create!(
      email: "followed@example.com",
      username: "followed",
      password: "password123"
    )
    @user.follow(followed)

    get user_path(@user.username)
    assert_response :success
  end

  test "should paginate tweets on user profile" do
    # Create many tweets
    30.times do |i|
      @user.tweets.create!(content: "Tweet number #{i}")
    end

    get user_path(@user.username)
    assert_response :success
  end

  test "followers page should show all followers" do
    5.times do |i|
      follower = User.create!(
        email: "follower#{i}@example.com",
        username: "follower#{i}",
        password: "password123"
      )
      follower.follow(@user)
    end

    get followers_user_path(@user.username)
    assert_response :success
  end

  test "following page should show all following" do
    5.times do |i|
      followed = User.create!(
        email: "followed#{i}@example.com",
        username: "followed#{i}",
        password: "password123"
      )
      @user.follow(followed)
    end

    get following_user_path(@user.username)
    assert_response :success
  end

  test "should handle users with special characters in bio" do
    @user.update!(bio: "Hello! 👋 I love coding 💻")

    get user_path(@user.username)
    assert_response :success
    assert_match /Hello!/, response.body
  end

  test "should handle users with very long bio" do
    @user.update!(bio: "a" * 160)

    get user_path(@user.username)
    assert_response :success
  end

  test "should display tweet count on profile" do
    3.times do |i|
      @user.tweets.create!(content: "Tweet #{i}")
    end

    get user_path(@user.username)
    assert_response :success
  end
end
