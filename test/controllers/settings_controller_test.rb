require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      email: "test@example.com",
      username: "testuser",
      password: "password123",
      password_confirmation: "password123"
    )
    sign_in @user
  end

  test "should require authentication for edit" do
    sign_out @user
    get settings_path
    assert_redirected_to new_user_session_path
  end

  test "should get edit when authenticated" do
    get settings_path
    assert_response :success
  end

  test "should require authentication for update" do
    sign_out @user
    patch settings_path, params: { user: { bio: "New bio" } }
    assert_redirected_to new_user_session_path
  end

  test "should update user profile with valid data" do
    patch settings_path, params: {
      user: {
        bio: "Updated bio",
        location: "New York",
        website: "https://example.com"
      }
    }

    assert_redirected_to user_path(@user.username)
    assert_equal "Profile updated successfully", flash[:notice]

    @user.reload
    assert_equal "Updated bio", @user.bio
    assert_equal "New York", @user.location
    assert_equal "https://example.com", @user.website
  end

  test "should not update with invalid bio length" do
    long_bio = "a" * 161
    patch settings_path, params: { user: { bio: long_bio } }

    assert_response :unprocessable_entity
    assert_select "li", /Bio is too long/
  end

  test "should not update with invalid website URL" do
    patch settings_path, params: { user: { website: "not a url" } }

    assert_response :unprocessable_entity
    assert_select "li", /Website/
  end

  test "should allow updating bio to blank" do
    @user.update!(bio: "Initial bio")

    patch settings_path, params: { user: { bio: "" } }

    assert_redirected_to user_path(@user.username)
    @user.reload
    assert_equal "", @user.bio
  end

  test "should allow updating location to blank" do
    @user.update!(location: "Initial location")

    patch settings_path, params: { user: { location: "" } }

    assert_redirected_to user_path(@user.username)
    @user.reload
    assert_equal "", @user.location
  end

  test "should allow updating website to blank" do
    @user.update!(website: "https://example.com")

    patch settings_path, params: { user: { website: "" } }

    assert_redirected_to user_path(@user.username)
    @user.reload
    assert_equal "", @user.website
  end

  test "should update only bio without affecting other fields" do
    @user.update!(location: "Original Location", website: "https://original.com")

    patch settings_path, params: { user: { bio: "New bio only" } }

    @user.reload
    assert_equal "New bio only", @user.bio
    assert_equal "Original Location", @user.location
    assert_equal "https://original.com", @user.website
  end

  test "should handle multiple profile updates" do
    # First update
    patch settings_path, params: { user: { bio: "First bio" } }
    assert_redirected_to user_path(@user.username)

    # Second update
    patch settings_path, params: { user: { bio: "Second bio" } }
    assert_redirected_to user_path(@user.username)

    @user.reload
    assert_equal "Second bio", @user.bio
  end
end
