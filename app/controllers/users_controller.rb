class UsersController < ApplicationController
  before_action :set_user

  def show
  end

  def followers
    @followers = @user.followers
  end

  def following
    @following = @user.following
  end

  private

  def set_user
    @user = User.find_by!(username: params[:username])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "User not found"
  end
end
