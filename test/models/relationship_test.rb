require "test_helper"

class RelationshipTest < ActiveSupport::TestCase
  def setup
    @user_one = users(:one)
    @user_two = users(:two)
    # Clear any existing relationships from fixtures
    Relationship.delete_all
    @relationship = Relationship.new(follower: @user_one, followed: @user_two)
  end

  # Basic validity
  test "should be valid with valid attributes" do
    assert @relationship.valid?
  end

  # Associations
  test "should belong to follower" do
    assert_respond_to @relationship, :follower
    assert_kind_of User, @relationship.follower
  end

  test "should belong to followed" do
    assert_respond_to @relationship, :followed
    assert_kind_of User, @relationship.followed
  end

  # Validations - presence
  test "should require follower_id" do
    @relationship.follower_id = nil
    assert_not @relationship.valid?
    assert_includes @relationship.errors[:follower_id], "can't be blank"
  end

  test "should require followed_id" do
    @relationship.followed_id = nil
    assert_not @relationship.valid?
    assert_includes @relationship.errors[:followed_id], "can't be blank"
  end

  # Validations - uniqueness
  test "should not allow duplicate relationships" do
    @relationship.save!
    duplicate = Relationship.new(follower: @user_one, followed: @user_two)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:follower_id], "has already been taken"
  end

  test "should allow user to follow multiple people" do
    # Create a third user
    user_three = User.create!(
      email: "user_three@example.com",
      username: "userthree",
      password: "password123"
    )

    @relationship.save!
    second_relationship = Relationship.new(follower: @user_one, followed: user_three)
    assert second_relationship.valid?
  end

  test "should allow user to be followed by multiple people" do
    # Create a third user
    user_three = User.create!(
      email: "user_three@example.com",
      username: "userthree",
      password: "password123"
    )

    @relationship.save!
    second_relationship = Relationship.new(follower: user_three, followed: @user_two)
    assert second_relationship.valid?
  end

  # Validations - cannot follow self
  test "should not allow user to follow themselves" do
    self_follow = Relationship.new(follower: @user_one, followed: @user_one)
    assert_not self_follow.valid?
    assert_includes self_follow.errors[:follower_id], "can't follow yourself"
  end

  # Database constraints
  test "should be destroyed when follower is destroyed" do
    @relationship.save!

    assert_difference "Relationship.count", -1 do
      @user_one.destroy
    end
  end

  test "should be destroyed when followed user is destroyed" do
    @relationship.save!

    assert_difference "Relationship.count", -1 do
      @user_two.destroy
    end
  end

  # User helper methods
  test "user should be able to follow another user" do
    @user_one.follow(@user_two)
    assert @user_one.following?(@user_two)
    assert @user_two.followers.include?(@user_one)
  end

  test "user should be able to unfollow another user" do
    @user_one.follow(@user_two)
    assert @user_one.following?(@user_two)

    @user_one.unfollow(@user_two)
    assert_not @user_one.following?(@user_two)
  end

  test "user should not follow themselves" do
    initial_count = @user_one.following.count
    @user_one.follow(@user_one)
    assert_equal initial_count, @user_one.following.count
  end

  test "following? should return false for non-followed users" do
    # Clear any existing relationships first
    Relationship.where(follower: @user_one, followed: @user_two).destroy_all
    assert_not @user_one.following?(@user_two)
  end

  test "following? should return true for followed users" do
    @user_one.follow(@user_two)
    assert @user_one.following?(@user_two)
  end

  # Collections
  test "user should have collection of followers" do
    @user_one.follow(@user_two)
    assert_respond_to @user_two, :followers
    assert_includes @user_two.followers, @user_one
  end

  test "user should have collection of following" do
    @user_one.follow(@user_two)
    assert_respond_to @user_one, :following
    assert_includes @user_one.following, @user_two
  end
end
