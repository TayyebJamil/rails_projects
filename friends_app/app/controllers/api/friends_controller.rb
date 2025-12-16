module Api
  class FriendsController < ApplicationController
    protect_from_forgery with: :null_session
    before_action :set_user_and_switch_tenant

    # GET /api/users/:user_id/friends
    def index
      friends = Friend.all
      render json: friends.as_json(only: [:id, :name, :created_at])
    ensure
      Apartment::Tenant.reset
    end

    # POST /api/users/:user_id/friends
    def create
      friend = Friend.new(friend_params)
      if friend.save
        render json: friend.as_json(only: [:id, :name, :created_at]), status: :created
      else
        render json: { errors: friend.errors.full_messages }, status: :unprocessable_entity
      end
    ensure
      Apartment::Tenant.reset
    end

    private

    def set_user_and_switch_tenant
      @user = User.find(params[:user_id])
      Apartment::Tenant.switch!(@user.tenant_name)
    end

    def friend_params
      params.permit(:name)
    end
  end
end
