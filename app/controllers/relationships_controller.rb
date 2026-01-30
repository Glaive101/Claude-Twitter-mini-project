class RelationshipsController < ApplicationController
  before_action :authenticate_user!

  def create
    @user = User.find(params[:followed_id])
    current_user.follow(@user)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("follow_button_#{@user.id}",
            partial: "shared/follow_button",
            locals: { user: @user, following: true }
          ),
          turbo_stream.replace("followers-count",
            html: current_user.following?(@user) ? @user.followers.count : @user.followers.count
          )
        ]
      end
      format.html { redirect_to @user }
    end
  end

  def destroy
    @user = Relationship.find(params[:id]).followed
    current_user.unfollow(@user)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.replace("follow_button_#{@user.id}",
            partial: "shared/follow_button",
            locals: { user: @user, following: false }
          ),
          turbo_stream.replace("followers-count",
            html: @user.followers.count
          )
        ]
      end
      format.html { redirect_to @user }
    end
  end
end
