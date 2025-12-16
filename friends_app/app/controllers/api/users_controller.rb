module Api
  class UsersController < ApplicationController
    protect_from_forgery with: :null_session

    # POST /api/users
    # Creates a global User and also creates their tenant database
    def create
      user = User.new(user_params)
      if user.save
        render json: { user: user.as_json(only: [:id, :name, :email, :is_admin]), tenant: user.tenant_name }, status: :created
      else
        render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def user_params
      params.permit(:name, :email, :is_admin)
    end
  end
end
