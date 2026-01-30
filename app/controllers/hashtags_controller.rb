# frozen_string_literal: true

class HashtagsController < ApplicationController
  def show
    @hashtag = Hashtag.find_by!(name: params[:id].downcase)
    @tweets = @hashtag.tweets.includes(:user).order(created_at: :desc)
  end
end
