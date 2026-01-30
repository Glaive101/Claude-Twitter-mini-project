require "test_helper"

class RelationshipsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    # Clear any existing relationships from fixtures
    Relationship.delete_all
    @user = users(:one)
    @other_user = users(:two)
  end

  # Authentication tests
  test "should require authentication for create" do
    assert_no_difference "Relationship.count" do
      post relationships_path, params: { followed_id: @other_user.id }
    end
    assert_redirected_to new_user_session_path
  end

  test "should require authentication for destroy" do
    sign_in @user
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)
    sign_out @user

    assert_no_difference "Relationship.count" do
      delete relationship_path(relationship)
    end
    assert_redirected_to new_user_session_path
  end

  # Create action tests
  test "should create relationship when authenticated" do
    sign_in @user

    assert_difference "Relationship.count", 1 do
      post relationships_path, params: { followed_id: @other_user.id }
    end
  end

  test "should follow user" do
    sign_in @user
    # Clear any existing relationship from fixtures
    Relationship.where(follower: @user, followed: @other_user).destroy_all
    assert_not @user.following?(@other_user)

    post relationships_path, params: { followed_id: @other_user.id }

    @user.reload
    assert @user.following?(@other_user)
  end

  test "should redirect to followed user after follow" do
    sign_in @user

    post relationships_path, params: { followed_id: @other_user.id }

    assert_redirected_to @other_user
  end

  test "should not create duplicate relationship" do
    sign_in @user
    @user.follow(@other_user)

    assert_no_difference "Relationship.count" do
      post relationships_path, params: { followed_id: @other_user.id }
    end
  end

  # Destroy action tests
  test "should destroy relationship when authenticated" do
    sign_in @user
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)

    assert_difference "Relationship.count", -1 do
      delete relationship_path(relationship)
    end
  end

  test "should unfollow user" do
    sign_in @user
    @user.follow(@other_user)
    assert @user.following?(@other_user)

    relationship = @user.active_relationships.find_by(followed: @other_user)
    delete relationship_path(relationship)

    @user.reload
    assert_not @user.following?(@other_user)
  end

  test "should redirect to unfollowed user after unfollow" do
    sign_in @user
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)

    delete relationship_path(relationship)

    assert_redirected_to @other_user
  end



  # Integration test - full workflow
  test "should handle complete follow and unfollow workflow" do
    sign_in @user

    # Clear any existing relationship from fixtures
    Relationship.where(follower: @user, followed: @other_user).destroy_all

    # Initially not following
    assert_not @user.following?(@other_user)

    # Follow user
    post relationships_path, params: { followed_id: @other_user.id }
    @user.reload
    assert @user.following?(@other_user)

    # Unfollow user
    relationship = @user.active_relationships.find_by(followed: @other_user)
    delete relationship_path(relationship)
    @user.reload
    assert_not @user.following?(@other_user)
  end

  # Edge cases and error handling
  test "should handle following non-existent user" do
    sign_in @user

    assert_no_difference "Relationship.count" do
      post relationships_path, params: { followed_id: 999999 }
    end
    # Should handle error gracefully (exact behavior depends on implementation)
  end

  test "should handle unfollowing non-existent relationship" do
    sign_in @user

    delete relationship_path(id: 999999)
    # Should respond with not found or redirect
    assert_response :not_found
  end

  test "should prevent user from following themselves" do
    sign_in @user

    post relationships_path, params: { followed_id: @user.id }

    @user.reload
    assert_not @user.following?(@user)
  end

  test "should handle rapid follow/unfollow cycles" do
    sign_in @user
    Relationship.delete_all

    # Follow
    post relationships_path, params: { followed_id: @other_user.id }
    @user.reload
    assert @user.following?(@other_user)

    # Unfollow
    relationship = @user.active_relationships.find_by(followed: @other_user)
    delete relationship_path(relationship)
    @user.reload
    assert_not @user.following?(@other_user)

    # Follow again
    post relationships_path, params: { followed_id: @other_user.id }
    @user.reload
    assert @user.following?(@other_user)
  end

  test "should update follower/following counts correctly" do
    sign_in @user
    Relationship.delete_all

    initial_following = @user.following.count
    initial_followers = @other_user.followers.count

    post relationships_path, params: { followed_id: @other_user.id }

    @user.reload
    @other_user.reload

    assert_equal initial_following + 1, @user.following.count
    assert_equal initial_followers + 1, @other_user.followers.count
  end

  test "should handle following multiple users" do
    sign_in @user
    Relationship.delete_all

    user_three = User.create!(
      email: "user_three@example.com",
      username: "userthree",
      password: "password123"
    )

    post relationships_path, params: { followed_id: @other_user.id }
    post relationships_path, params: { followed_id: user_three.id }

    @user.reload
    assert_equal 2, @user.following.count
  end

  test "should handle user being followed by multiple users" do
    sign_in @user
    Relationship.delete_all

    user_three = User.create!(
      email: "user_three@example.com",
      username: "userthree",
      password: "password123"
    )

    post relationships_path, params: { followed_id: @other_user.id }

    sign_out @user
    sign_in user_three
    post relationships_path, params: { followed_id: @other_user.id }

    @other_user.reload
    assert_equal 2, @other_user.followers.count
  end

  test "should only allow user to delete their own relationships" do
    sign_in @user
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)

    # Switch to another user
    sign_out @user
    sign_in @other_user

    # Try to delete the first user's relationship
    delete relationship_path(relationship)

    # Relationship should still exist (authorization should prevent deletion)
    assert Relationship.exists?(relationship.id)
  end

  test "should handle turbo stream format for create" do
    sign_in @user
    Relationship.delete_all

    post relationships_path, params: { followed_id: @other_user.id }, as: :turbo_stream
    # Should respond with success for turbo stream
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "should handle turbo stream format for destroy" do
    sign_in @user
    Relationship.delete_all
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)

    delete relationship_path(relationship), as: :turbo_stream
    # Should respond with success for turbo stream
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end
end
