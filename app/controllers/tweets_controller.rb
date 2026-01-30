# frozen_string_literal: true

class TweetsController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_tweet, only: [:show, :destroy]
  before_action :authorize_user!, only: [:destroy]

  def index
    if user_signed_in?
      # Show tweets from followed users + current user's own tweets
      following_ids = current_user.following.pluck(:id)
      @tweets = Tweet.where(user_id: [current_user.id, *following_ids])
                     .includes(:user)
                     .order(created_at: :desc)
                     .page(params[:page])
                     .per(25)
      @tweet = Tweet.new
    else
      # Show all tweets for non-authenticated users
      @tweets = Tweet.includes(:user)
                     .order(created_at: :desc)
                     .page(params[:page])
                     .per(25)
    end
  end

  def create
    @tweet = current_user.tweets.build(tweet_params)

    if @tweet.save
      redirect_to root_path, notice: "Tweet posted successfully!"
    else
      @tweets = Tweet.includes(:user).page(params[:page]).per(25)
      render :index, status: :unprocessable_entity
    end
  end

  def show
    # @tweet set by before_action
  end

  def destroy
    @tweet.destroy
    redirect_to root_path, notice: "Tweet deleted successfully."
  end

  private

  def set_tweet
    @tweet = Tweet.find(params[:id])
  end

  def authorize_user!
    unless @tweet.user == current_user
      redirect_to root_path, alert: "You are not authorized to perform this action."
    end
  end

  def tweet_params
    params.require(:tweet).permit(:content)
  end
end
