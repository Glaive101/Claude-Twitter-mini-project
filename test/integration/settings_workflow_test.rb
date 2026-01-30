require "test_helper"

class SettingsWorkflowTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      email: "testuser@example.com",
      username: "testuser",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "complete settings workflow - update profile fields" do
    # Step 1: Login
    post user_session_path, params: {
      user: { email: @user.email, password: "password123" }
    }
    assert_redirected_to root_path
    follow_redirect!

    # Step 2: Navigate to settings
    get settings_path
    assert_response :success
    assert_select "h1", text: /Edit Profile/i

    # Step 3: Update profile with valid data
    patch settings_path, params: {
      user: {
        bio: "Software developer passionate about Ruby on Rails 💎",
        location: "San Francisco, CA",
        website: "https://example.com"
      }
    }
    assert_redirected_to user_path(@user.username)
    follow_redirect!

    # Step 4: Verify changes appear on profile
    assert_response :success
    @user.reload
    assert_equal "Software developer passionate about Ruby on Rails 💎", @user.bio
    assert_equal "San Francisco, CA", @user.location
    assert_equal "https://example.com", @user.website

    # Profile page should display the updated information
    assert_select "div.info-content", text: /Software developer passionate about Ruby on Rails/
  end

  test "settings validation - bio too long" do
    sign_in @user

    # Navigate to settings
    get settings_path
    assert_response :success

    # Try to update with bio that's too long (>160 characters)
    long_bio = "a" * 161
    patch settings_path, params: {
      user: { bio: long_bio }
    }

    # Should render edit page with error
    assert_response :unprocessable_entity
    assert_select "li", text: /Bio is too long/

    # Verify bio was NOT updated
    @user.reload
    assert_not_equal long_bio, @user.bio
  end

  test "settings validation - invalid website URL" do
    sign_in @user

    # Navigate to settings
    get settings_path
    assert_response :success

    # Try to update with invalid URL
    patch settings_path, params: {
      user: { website: "not a valid url" }
    }

    # Should render edit page with error
    assert_response :unprocessable_entity
    assert_select "li", text: /Website must be a valid URL/

    # Verify website was NOT updated
    @user.reload
    assert_not_equal "not a valid url", @user.website
  end

  test "settings allows blank/empty values" do
    sign_in @user

    # First, set some values
    @user.update!(
      bio: "Initial bio",
      location: "Initial location",
      website: "https://initial.com"
    )

    # Clear all fields
    patch settings_path, params: {
      user: {
        bio: "",
        location: "",
        website: ""
      }
    }

    assert_redirected_to user_path(@user.username)

    # Verify fields are cleared
    @user.reload
    assert_equal "", @user.bio
    assert_equal "", @user.location
    assert_equal "", @user.website
  end

  test "complete user journey - registration to settings" do
    # Step 1: Register new user
    post user_registration_path, params: {
      user: {
        username: "newuser",
        email: "newuser@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }
    assert_redirected_to root_path

    # Get the newly created user
    new_user = User.find_by(username: "newuser")
    assert_not_nil new_user

    # Step 2: Navigate to settings
    get settings_path
    assert_response :success

    # Step 3: Update profile
    patch settings_path, params: {
      user: {
        bio: "New user exploring ChirpFlow!",
        location: "New York, NY",
        website: "https://newuser.com"
      }
    }
    assert_redirected_to user_path(new_user.username)

    # Step 4: Verify profile updated
    new_user.reload
    assert_equal "New user exploring ChirpFlow!", new_user.bio
    assert_equal "New York, NY", new_user.location
    assert_equal "https://newuser.com", new_user.website

    # Step 5: View profile
    get user_path(new_user.username)
    assert_response :success
    assert_select "div.info-content", text: /New user exploring ChirpFlow!/
  end

  test "settings integrates with Phase 1-5 features" do
    sign_in @user

    # Update profile via settings
    patch settings_path, params: {
      user: {
        bio: "Rails developer who loves to tweet! 🚀",
        location: "Austin, TX",
        website: "https://mysite.com"
      }
    }
    assert_redirected_to user_path(@user.username)

    # Create a tweet (Phase 2)
    post tweets_path, params: {
      tweet: { content: "Just updated my profile! #excited" }
    }
    assert_redirected_to root_path

    # Verify tweet was created
    tweet = @user.tweets.last
    assert_not_nil tweet
    assert_equal "Just updated my profile! #excited", tweet.content

    # View profile - should show both profile info AND tweets
    get user_path(@user.username)
    assert_response :success
    assert_select "div.info-content", text: /Rails developer who loves to tweet!/
  end

  test "multiple profile updates persist correctly" do
    sign_in @user

    # First update
    patch settings_path, params: {
      user: { bio: "First bio" }
    }
    assert_redirected_to user_path(@user.username)

    @user.reload
    assert_equal "First bio", @user.bio

    # Second update
    patch settings_path, params: {
      user: {
        bio: "Updated bio",
        location: "Boston, MA"
      }
    }
    assert_redirected_to user_path(@user.username)

    @user.reload
    assert_equal "Updated bio", @user.bio
    assert_equal "Boston, MA", @user.location

    # Third update - partial update
    patch settings_path, params: {
      user: { website: "https://newsite.com" }
    }
    assert_redirected_to user_path(@user.username)

    @user.reload
    assert_equal "Updated bio", @user.bio  # Should not change
    assert_equal "Boston, MA", @user.location  # Should not change
    assert_equal "https://newsite.com", @user.website  # Should update
  end
end
