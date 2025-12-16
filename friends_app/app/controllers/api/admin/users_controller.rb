module Api
  module Admin
    class UsersController < ApplicationController
      protect_from_forgery with: :null_session

      before_action :require_admin!

      # GET /api/admin/users?as_admin_id=1
      def index
        users = User.all
        render json: users.as_json(only: [:id, :name, :email, :is_admin, :tenant_name])
      end

      # GET /api/admin/users/:id/friends?as_admin_id=1
      def friends
        user = User.find(params[:id])
        Apartment::Tenant.switch!(user.tenant_name)
        friends = Friend.all
        render json: friends.as_json(only: [:id, :name, :created_at])
      ensure
        Apartment::Tenant.reset
      end

      # POST /api/admin/switch_tenant/:user_id?as_admin_id=1
      # For demo: explicitly switch to a tenant and report the current tenant.
      def switch_tenant
        user = User.find(params[:user_id])
        Apartment::Tenant.switch!(user.tenant_name)
        render json: { switched_to: user.tenant_name }
      ensure
        Apartment::Tenant.reset
      end

      private

      def require_admin!
        admin_id = params[:as_admin_id]
        unless admin_id && (admin = User.find_by(id: admin_id)) && admin.is_admin?
          render json: { error: 'admin privileges required (pass as_admin_id)' }, status: :forbidden
        end
      end
    end
  end
end
