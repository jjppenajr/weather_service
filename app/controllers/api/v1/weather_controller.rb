class Api::V1::WeatherController < ApplicationController
  def show
    service = WeatherServiceManager.new
    weather_data = service.fetch_weather(city: params[:city] || "Melbourne")
    render json: weather_data.to_h
  rescue WeatherServiceError => e
    render json: { error: e.message }, status: :service_unavailable
  rescue StandardError => e
    Rails.logger.error("Unexpected error: #{e.message}")
    render json: { error: "Internal server error" }, status: :internal_server_error
  end
end
