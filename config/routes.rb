Rails.application.routes.draw do
  scope module: 'api' do
    namespace :v1 do
      get "weather", to: "weather#show"
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
