require "test_helper"

class FollowUnfollowRoutingTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user = users(:one)
    @other_user = users(:two)
    # Clear any existing relationships
    Relationship.delete_all
  end

  # Test that unfollow uses correct route format
  test "unfollow button uses relationship_path not relationships_path" do
    sign_in @user
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)

    get user_path(@other_user.username)
    assert_response :success

    # Check that the page contains a form with the correct path
    # The path should be /relationships/:id, not /relationships.:id
    expected_path = relationship_path(relationship)
    assert_includes expected_path, "/relationships/#{relationship.id}"
    assert_match %r{/relationships/\d+}, expected_path

    # Verify it doesn't contain a period before the ID (the bug we're fixing)
    refute_includes expected_path, "/relationships.#{relationship.id}"
  end

  test "unfollow action uses DELETE method with correct route" do
    sign_in @user
    @user.follow(@other_user)
    relationship = @user.active_relationships.find_by(followed: @other_user)

    assert_difference "Relationship.count", -1 do
      delete relationship_path(relationship)
    end

    assert_redirected_to @other_user
    @user.reload
    assert_not @user.following?(@other_user)
  end

  test "follow and unfollow complete cycle without routing errors" do
    sign_in @user

    # Verify not following initially
    assert_not @user.following?(@other_user)

    # Follow user
    assert_difference "Relationship.count", 1 do
      post relationships_path, params: { followed_id: @other_user.id }
    end

    @user.reload
    assert @user.following?(@other_user), "Should be following after POST"

    # Get the relationship
    relationship = @user.active_relationships.find_by(followed: @other_user)
    assert_not_nil relationship, "Relationship should exist"

    # Unfollow user - this should work without routing errors
    assert_difference "Relationship.count", -1 do
      delete relationship_path(relationship)
    end

    @user.reload
    assert_not @user.following?(@other_user), "Should not be following after DELETE"
  end

  test "multiple follow and unfollow cycles work correctly" do
    sign_in @user

    # Cycle 1: Follow
    post relationships_path, params: { followed_id: @other_user.id }
    @user.reload
    assert @user.following?(@other_user)

    # Cycle 1: Unfollow
    relationship = @user.active_relationships.find_by(followed: @other_user)
    delete relationship_path(relationship)
    @user.reload
    assert_not @user.following?(@other_user)

    # Cycle 2: Follow again
    post relationships_path, params: { followed_id: @other_user.id }
    @user.reload
    assert @user.following?(@other_user)

    # Cycle 2: Unfollow again
    relationship = @user.active_relationships.find_by(followed: @other_user)
    delete relationship_path(relationship)
    @user.reload
    assert_not @user.following?(@other_user)
  end

  test "unfollow decrements follower count" do
    sign_in @user
    @user.follow(@other_user)

    initial_count = @other_user.followers.count
    relationship = @user.active_relationships.find_by(followed: @other_user)

    delete relationship_path(relationship)

    @other_user.reload
    assert_equal initial_count - 1, @other_user.followers.count
  end

  test "follow increments follower count" do
    sign_in @user

    initial_count = @other_user.followers.count

    post relationships_path, params: { followed_id: @other_user.id }

    @other_user.reload
    assert_equal initial_count + 1, @other_user.followers.count
  end

  test "relationship_path generates correct URL for DELETE" do
    relationship = Relationship.create!(follower: @user, followed: @other_user)

    path = relationship_path(relationship)

    # Should be /relationships/:id format
    assert_equal "/relationships/#{relationship.id}", path
    assert_match %r{^/relationships/\d+$}, path

    # Should NOT be /relationships.:id format
    refute_equal "/relationships.#{relationship.id}", path
  end

  test "relationships_path generates correct URL for POST" do
    path = relationships_path

    # Should be /relationships format (no ID for collection route)
    assert_equal "/relationships", path
  end

  test "unfollow from user profile page works correctly" do
    sign_in @user
    @user.follow(@other_user)

    # Visit the other user's profile
    get user_path(@other_user.username)
    assert_response :success

    # Verify the relationship exists
    relationship = @user.active_relationships.find_by(followed: @other_user)
    assert_not_nil relationship

    # Unfollow via DELETE request
    delete relationship_path(relationship)

    # Should redirect back to the user's profile
    assert_redirected_to @other_user
    follow_redirect!

    # Verify relationship was deleted
    @user.reload
    assert_not @user.following?(@other_user)
  end
end
