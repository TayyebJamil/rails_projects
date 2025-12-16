module TenantManager
  extend self

  # Create a tenant database and ensure the tenant schema (friends table) exists.
  def create_tenant_for(user)
    tenant = user.tenant_name
    # Apartment::Tenant.create will create a new database (db strategy)
    begin
      Apartment::Tenant.create(tenant)
    rescue => e
      Rails.logger.warn "Apartment::Tenant.create(#{tenant}) failed: "; Rails.logger.warn e.message
    end

    # Switch into tenant and create friends table if missing
    begin
      Apartment::Tenant.switch!(tenant)
      unless ActiveRecord::Base.connection.data_source_exists?('friends')
        ActiveRecord::Schema.define do
          create_table :friends, force: true do |t|
            t.string :name
            t.timestamps
          end
        end
      end
    ensure
      Apartment::Tenant.reset
    end
  end

  def switch_to_user_by_id(user_id)
    user = User.find(user_id)
    Apartment::Tenant.switch!(user.tenant_name)
  end
end
