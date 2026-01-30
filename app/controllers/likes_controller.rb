# frozen_string_literal: true

class LikesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_tweet, only: [:create]
  before_action :set_like, only: [:destroy]

  # POST /likes
  def create
    @like = current_user.likes.build(tweet: @tweet)

    respond_to do |format|
      if @like.save
        format.turbo_stream
        format.html { redirect_to @tweet, notice: "Tweet liked successfully." }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "like_button_#{@tweet.id}",
            partial: "likes/like_button",
            locals: { tweet: @tweet }
          ), status: :unprocessable_entity
        end
        format.html { redirect_to @tweet, alert: "Unable to like tweet." }
      end
    end
  end

  # DELETE /likes/:id
  def destroy
    @tweet = @like.tweet
    @like.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @tweet, notice: "Tweet unliked successfully." }
    end
  end

  private

  def set_tweet
    @tweet = Tweet.find(params[:tweet_id])
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.turbo_stream { render turbo_stream: [], status: :not_found }
      format.html { redirect_to root_path, alert: "Tweet not found." }
    end
  end

  def set_like
    @like = current_user.likes.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.turbo_stream { render turbo_stream: [], status: :not_found }
      format.html { redirect_to root_path, alert: "Like not found." }
    end
  end
end
