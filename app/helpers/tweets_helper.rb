module TweetsHelper
  HASHTAG_REGEX = /#([a-zA-Z0-9_]+)/
  MENTION_REGEX = /@([a-zA-Z0-9_]+)/

  # Converts tweet content into HTML with clickable hashtags and mentions.
  # Also escapes HTML for security and preserves line breaks.
  #
  # Process:
  # 1. Escape HTML entities to prevent XSS attacks
  # 2. Convert #hashtags to clickable links (only if they contain letters)
  # 3. Convert @mentions to clickable user profile links
  # 4. Convert newlines to <br> tags for proper formatting
  #
  # @param content [String] the raw tweet content
  # @return [String] HTML-safe formatted content with links
  def linkify(content)
    return '' if content.blank?

    # Escape HTML first for security (prevents XSS attacks)
    html_content = ERB::Util.html_escape(content)

    # Convert hashtags to links (skip pure numeric hashtags like #100)
    html_content = html_content.gsub(HASHTAG_REGEX) do |match|
      hashtag = $1
      if hashtag.match?(/[a-zA-Z]/)
        link_to(match, hashtag_path(hashtag), class: 'hashtag-link')
      else
        match  # Return unchanged if no letters
      end
    end

    # Convert mentions to user profile links
    html_content = html_content.gsub(MENTION_REGEX) do |match|
      username = $1
      link_to(match, user_path(username), class: 'mention-link')
    end

    # Convert newlines to <br> tags for proper display
    html_content = simple_format(html_content, {}, sanitize: false)

    html_content.html_safe
  end
end
