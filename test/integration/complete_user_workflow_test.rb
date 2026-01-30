require "test_helper"

class CompleteUserWorkflowTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "complete user journey - registration to full interaction" do
    # Step 1: Register a new user
    post user_registration_path, params: {
      user: {
        username: "newuser",
        email: "newuser@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success

    new_user = User.find_by(username: "newuser")
    assert_not_nil new_user

    # Step 2: Update profile settings
    get settings_path
    assert_response :success

    patch settings_path, params: {
      user: {
        bio: "New to ChirpFlow! Love coding!",
        location: "Seattle, WA",
        website: "https://newuser.dev"
      }
    }
    assert_redirected_to user_path(new_user.username)
    follow_redirect!
    assert_response :success

    new_user.reload
    assert_equal "New to ChirpFlow! Love coding!", new_user.bio

    # Step 3: Create first tweet with hashtags and mentions
    other_user = users(:one)

    post tweets_path, params: {
      tweet: { content: "Hello @#{other_user.username}! Loving #ruby and #rails!" }
    }
    assert_redirected_to root_path
    follow_redirect!

    tweet = new_user.tweets.last
    assert_not_nil tweet
    assert_equal 2, tweet.hashtags.count
    assert_equal 1, tweet.mentions.count

    # Step 4: View own profile
    get user_path(new_user.username)
    assert_response :success
    assert_select "h1", new_user.username

    # Step 5: Follow another user
    post relationships_path, params: { followed_id: other_user.id }
    assert_redirected_to other_user
    follow_redirect!

    new_user.reload
    assert new_user.following?(other_user)

    # Step 6: View following list
    get following_user_path(new_user.username)
    assert_response :success

    # Step 7: Like a tweet
    other_tweet = tweets(:one)
    post likes_path, params: { tweet_id: other_tweet.id }
    assert_redirected_to other_tweet

    new_user.reload
    assert new_user.liked?(other_tweet)

    # Step 8: Unlike the tweet
    like = new_user.likes.find_by(tweet: other_tweet)
    delete like_path(like)
    assert_redirected_to other_tweet

    new_user.reload
    assert_not new_user.liked?(other_tweet)

    # Step 9: Unfollow the user
    relationship = new_user.active_relationships.find_by(followed: other_user)
    delete relationship_path(relationship)
    assert_redirected_to other_user

    new_user.reload
    assert_not new_user.following?(other_user)

    # Step 10: Delete own tweet
    delete tweet_path(tweet)
    assert_redirected_to root_path

    assert_not Tweet.exists?(tweet.id)
  end

  test "multiple users interacting - complex social scenario" do
    # Create three users
    user_alice = User.create!(
      username: "alice",
      email: "alice@example.com",
      password: "password123"
    )

    user_bob = User.create!(
      username: "bob",
      email: "bob@example.com",
      password: "password123"
    )

    user_charlie = User.create!(
      username: "charlie",
      email: "charlie@example.com",
      password: "password123"
    )

    # Alice follows Bob and Charlie
    sign_in user_alice
    post relationships_path, params: { followed_id: user_bob.id }
    post relationships_path, params: { followed_id: user_charlie.id }

    user_alice.reload
    assert_equal 2, user_alice.following.count

    # Bob creates a tweet mentioning Alice
    sign_out user_alice
    sign_in user_bob

    post tweets_path, params: {
      tweet: { content: "Hey @alice, check out #rubyonrails!" }
    }

    bob_tweet = user_bob.tweets.last
    assert_equal 1, bob_tweet.mentions.count
    assert_includes bob_tweet.mentioned_users, user_alice

    # Charlie likes Bob's tweet
    sign_out user_bob
    sign_in user_charlie

    post likes_path, params: { tweet_id: bob_tweet.id }
    user_charlie.reload
    assert user_charlie.liked?(bob_tweet)

    # Alice likes Bob's tweet and replies
    sign_out user_charlie
    sign_in user_alice

    post likes_path, params: { tweet_id: bob_tweet.id }
    user_alice.reload
    assert user_alice.liked?(bob_tweet)

    post tweets_path, params: {
      tweet: { content: "Thanks @bob! I love #rubyonrails too!" }
    }

    alice_tweet = user_alice.tweets.last
    assert_includes alice_tweet.mentioned_users, user_bob

    # Bob follows Alice back
    sign_out user_alice
    sign_in user_bob

    post relationships_path, params: { followed_id: user_alice.id }
    user_bob.reload
    assert user_bob.following?(user_alice)

    # Verify mutual following
    assert user_alice.following?(user_bob)
    assert user_bob.following?(user_alice)

    # Verify tweet is liked by both Alice and Charlie
    bob_tweet.reload
    assert_equal 2, bob_tweet.likes_count
  end

  test "hashtag discovery workflow" do
    user = users(:one)
    sign_in user

    # Create tweets with various hashtags
    post tweets_path, params: {
      tweet: { content: "Learning #ruby today!" }
    }

    post tweets_path, params: {
      tweet: { content: "Building apps with #rails and #ruby" }
    }

    post tweets_path, params: {
      tweet: { content: "Check out this #tutorial for #ruby beginners" }
    }

    # Visit hashtag page
    get hashtag_path("ruby")
    assert_response :success

    # Should see all tweets with #ruby
    ruby_hashtag = Hashtag.find_by(name: "ruby")
    assert_not_nil ruby_hashtag
    assert ruby_hashtag.tweets.count >= 3
  end

  test "timeline curation workflow" do
    # Create fresh users to avoid FK constraint issues
    unique_id = rand(1000)
    user = User.create!(
      username: "tuser#{unique_id}",
      email: "tuser#{unique_id}@example.com",
      password: "password123"
    )

    followed_user = User.create!(
      username: "fuser#{unique_id}",
      email: "fuser#{unique_id}@example.com",
      password: "password123"
    )

    # Create some tweets before following
    sign_in followed_user
    post tweets_path, params: {
      tweet: { content: "Tweet before being followed" }
    }
    old_tweet = followed_user.tweets.last

    # User follows followed_user
    sign_out followed_user
    sign_in user

    post relationships_path, params: { followed_id: followed_user.id }
    user.reload
    assert user.following?(followed_user)

    # Check timeline shows old tweet
    get root_path
    assert_response :success
    assert_match /Tweet before being followed/, response.body

    # Followed user creates new tweet
    sign_out user
    sign_in followed_user

    post tweets_path, params: {
      tweet: { content: "New tweet after being followed" }
    }

    # User checks timeline again
    sign_out followed_user
    sign_in user

    get root_path
    assert_response :success
    assert_match /New tweet after being followed/, response.body

    # User unfollows
    relationship = user.active_relationships.find_by(followed: followed_user)
    delete relationship_path(relationship)

    # Check timeline no longer shows tweets
    get root_path
    assert_response :success
    assert_no_match /Tweet before being followed/, response.body
    assert_no_match /New tweet after being followed/, response.body
  end

  test "profile editing and visibility workflow" do
    user = users(:one)
    sign_in user

    # Update profile multiple times
    patch settings_path, params: {
      user: {
        bio: "First version of bio",
        location: "City A"
      }
    }

    user.reload
    assert_equal "First version of bio", user.bio

    # Visit profile to verify changes
    get user_path(user.username)
    assert_response :success
    assert_match /First version of bio/, response.body

    # Update again
    patch settings_path, params: {
      user: {
        bio: "Updated version of bio",
        website: "https://example.com"
      }
    }

    user.reload
    assert_equal "Updated version of bio", user.bio
    assert_equal "https://example.com", user.website

    # Visit profile again
    get user_path(user.username)
    assert_response :success
    assert_match /Updated version of bio/, response.body
  end

  test "error handling and validation workflow" do
    user = users(:one)
    sign_in user

    # Try to create invalid tweet (too long)
    post tweets_path, params: {
      tweet: { content: "a" * 281 }
    }
    assert_response :unprocessable_entity

    # Try to create invalid tweet (empty)
    post tweets_path, params: {
      tweet: { content: "" }
    }
    assert_response :unprocessable_entity

    # Try to update profile with invalid data
    patch settings_path, params: {
      user: {
        bio: "a" * 161
      }
    }
    assert_response :unprocessable_entity

    # Try to update profile with invalid URL
    patch settings_path, params: {
      user: {
        website: "not a url"
      }
    }
    assert_response :unprocessable_entity

    # Verify user data wasn't corrupted
    user.reload
    assert user.bio.length <= 160 if user.bio
  end

  test "unauthorized actions workflow" do
    user_one = users(:one)
    user_two = users(:two)

    # User one creates a tweet
    sign_in user_one
    post tweets_path, params: {
      tweet: { content: "User one's tweet" }
    }
    user_one_tweet = user_one.tweets.last

    # User two tries to delete user one's tweet
    sign_out user_one
    sign_in user_two

    delete tweet_path(user_one_tweet)
    assert_redirected_to root_path
    assert_equal "You are not authorized to perform this action.", flash[:alert]

    # Tweet should still exist
    assert Tweet.exists?(user_one_tweet.id)

    # User two creates a like
    post likes_path, params: { tweet_id: user_one_tweet.id }
    user_two_like = user_two.likes.find_by(tweet: user_one_tweet)

    # User one tries to delete user two's like
    sign_out user_two
    sign_in user_one

    delete like_path(user_two_like)

    # Like should still exist
    assert Like.exists?(user_two_like.id)
  end

  test "guest user workflow" do
    # Guest visits homepage
    get root_path
    assert_response :success

    # Should see all tweets (public timeline)
    assert_select ".tweet-card"

    # Guest visits user profile
    user = users(:one)
    get user_path(user.username)
    assert_response :success

    # Guest tries to create tweet
    post tweets_path, params: {
      tweet: { content: "Guest tweet" }
    }
    assert_redirected_to new_user_session_path

    # Guest tries to like
    tweet = tweets(:one)
    post likes_path, params: { tweet_id: tweet.id }
    assert_redirected_to new_user_session_path

    # Guest tries to follow
    post relationships_path, params: { followed_id: user.id }
    assert_redirected_to new_user_session_path
  end

  test "cascading deletes workflow" do
    # Create user with full activity
    user = User.create!(
      username: "deleteme",
      email: "deleteme@example.com",
      password: "password123"
    )

    other_user = users(:one)

    sign_in user

    # Create tweets
    post tweets_path, params: {
      tweet: { content: "Tweet with #hashtag and @#{other_user.username}" }
    }
    user_tweet = user.tweets.last

    # Create likes
    post likes_path, params: { tweet_id: tweets(:one).id }

    # Create relationships
    post relationships_path, params: { followed_id: other_user.id }

    user.reload
    initial_tweet_count = user.tweets.count
    initial_like_count = user.likes.count
    initial_relationship_count = user.active_relationships.count

    assert initial_tweet_count > 0
    assert initial_like_count > 0
    assert initial_relationship_count > 0

    # Delete user
    sign_out user

    assert_difference "User.count", -1 do
      assert_difference "Tweet.count", -initial_tweet_count do
        assert_difference "Like.count", -initial_like_count do
          assert_difference "Relationship.count", -initial_relationship_count do
            user.destroy
          end
        end
      end
    end
  end
end
