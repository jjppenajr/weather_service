require 'rails_helper'

RSpec.describe 'Api::V1::Weather', type: :request do
  describe 'GET /v1/weather' do
    context 'with successful response' do
      it 'returns weather data in JSON format' do
        weather_data = WeatherData.new(temperature_degrees: 25, wind_speed: 15)

        allow_any_instance_of(WeatherServiceManager).to receive(:fetch_weather)
          .and_return(weather_data)

        get '/v1/weather'

        expect(response).to have_http_status(:success)
        expect(response.content_type).to include('application/json')
        body = JSON.parse(response.body)
        expect(body['temperature_degrees']).to eq(25)
        expect(body['wind_speed']).to eq(15)
      end
    end

    context 'with city parameter' do
      it 'accepts city query parameter' do
        weather_data = WeatherData.new(temperature_degrees: 20, wind_speed: 10)
        allow_any_instance_of(WeatherServiceManager).to receive(:fetch_weather)
          .and_return(weather_data)

        get '/v1/weather', params: { city: 'Sydney' }

        expect(response).to have_http_status(:success)
        body = JSON.parse(response.body)
        expect(body['temperature_degrees']).to eq(20)
        expect(body['wind_speed']).to eq(10)
      end
    end

    context 'when all providers fail' do
      it 'returns service unavailable error' do
        allow_any_instance_of(WeatherServiceManager).to receive(:fetch_weather)
          .and_raise(WeatherServiceError.new('Unable to fetch weather from all providers'))

        get '/v1/weather'

        expect(response).to have_http_status(:service_unavailable)
        body = JSON.parse(response.body)
        expect(body['error']).to include('Unable to fetch weather')
      end
    end

    context 'when unexpected error occurs' do
      it 'returns internal server error' do
        allow_any_instance_of(WeatherServiceManager).to receive(:fetch_weather)
          .and_raise(StandardError.new('Unexpected error'))

        get '/v1/weather'

        expect(response).to have_http_status(:internal_server_error)
        body = JSON.parse(response.body)
        expect(body['error']).to eq('Internal server error')
      end
    end
  end
end
