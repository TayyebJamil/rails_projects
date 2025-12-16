class Friend < ApplicationRecord
  # Friend model is stored inside each tenant database
  validates :name, presence: true
end
