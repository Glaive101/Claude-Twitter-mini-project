# frozen_string_literal: true

require "test_helper"

class TweetsHelperTest < ActionView::TestCase
  test "linkify should convert hashtags to links" do
    content = "Check out #ruby programming!"
    result = linkify(content)

    assert_includes result, 'href="/hashtags/ruby"'
    assert_includes result, 'class="hashtag-link"'
    assert_includes result, "#ruby"
  end

  test "linkify should convert mentions to links" do
    user = users(:one)
    content = "Hey @#{user.username} what's up?"
    result = linkify(content)

    assert_includes result, "href=\"/#{user.username}\""
    assert_includes result, 'class="mention-link"'
    assert_includes result, "@#{user.username}"
  end

  test "linkify should handle both hashtags and mentions" do
    user = users(:one)
    content = "Hey @#{user.username} check out #ruby!"
    result = linkify(content)

    assert_includes result, 'href="/hashtags/ruby"'
    assert_includes result, "href=\"/#{user.username}\""
  end

  test "linkify should handle multiple hashtags" do
    content = "#ruby and #rails are awesome!"
    result = linkify(content)

    assert_includes result, 'href="/hashtags/ruby"'
    assert_includes result, 'href="/hashtags/rails"'
  end

  test "linkify should escape HTML" do
    content = "<script>alert('xss')</script> #safe"
    result = linkify(content)

    assert_not_includes result, "<script>"
    assert_includes result, "&lt;script&gt;"
  end

  test "linkify should preserve newlines" do
    content = "Line 1\nLine 2\n#ruby"
    result = linkify(content)

    assert_includes result, "<p>"
    assert_includes result, 'href="/hashtags/ruby"'
  end

  test "linkify should handle empty content" do
    result = linkify("")
    assert_equal "", result
  end

  test "linkify should handle nil content" do
    result = linkify(nil)
    assert_equal "", result
  end

  test "linkify should handle hashtags with underscores and numbers" do
    content = "Check out #ruby_on_rails2024"
    result = linkify(content)

    assert_includes result, 'href="/hashtags/ruby_on_rails2024"'
  end

  test "linkify should not linkify invalid hashtag patterns" do
    content = "Price is #100 dollars"
    result = linkify(content)

    # Should not create a link for #100 (numbers only)
    assert_not_includes result, 'href="/hashtags/100"'
  end
end
