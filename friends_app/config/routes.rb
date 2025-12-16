Rails.application.routes.draw do
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html

  namespace :api do
    resources :users, only: [:create] do
      resources :friends, only: [:index, :create], controller: 'friends'
    end

    namespace :admin do
      get 'users', to: 'users#index'
      get 'users/:id/friends', to: 'users#friends'
      post 'switch_tenant/:user_id', to: 'users#switch_tenant'
    end
  end
end
