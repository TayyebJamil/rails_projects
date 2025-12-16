class User < ApplicationRecord
  # Users live in the global database (excluded by Apartment)
  validates :name, :email, presence: true
  validates :email, uniqueness: true

  after_create :create_tenant_database

  # Build a deterministic tenant db name from the user's name.
  # Examples: John -> db_john, Alice Doe -> db_alice_doe
  def tenant_name
    "db_#{name.to_s.downcase.gsub(/[^a-z0-9]+/, '_').gsub(/^_|_$/, '')}"
  end

  private

  def create_tenant_database
    # Create the tenant database and run tenant schema setup.
    TenantManager.create_tenant_for(self)
  end
end
