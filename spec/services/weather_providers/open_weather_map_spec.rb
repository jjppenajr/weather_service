require 'rails_helper'

RSpec.describe WeatherProviders::OpenWeatherMap, type: :model do
  let(:api_key) { 'test_api_key' }
  subject { described_class.new(api_key: api_key) }

  describe '#fetch' do
    it 'fetches weather data and converts Kelvin to Celsius' do
      response = double(
        success?: true,
        parsed_response: {
          "main" => {
            "temp" => 298.15  # 25°C in Kelvin
          },
          "wind" => {
            "speed" => 15.5
          },
          "cod" => "200"
        }
      )
      allow(HTTParty).to receive(:get).and_return(response)

      result = subject.fetch(city: 'Melbourne')

      expect(result).to be_a(WeatherData)
      expect(result.temperature_degrees).to eq(25)  # Converted from Kelvin
      expect(result.wind_speed).to eq(16)
    end

    it 'raises WeatherProviderError on API failure' do
      allow(HTTParty).to receive(:get).and_raise(StandardError.new('Connection failed'))

      expect {
        subject.fetch(city: 'Melbourne')
      }.to raise_error(WeatherProviderError)
    end

    it 'raises WeatherProviderError on timeout' do
      allow(HTTParty).to receive(:get).and_raise(Timeout::Error.new('timeout'))

      expect {
        subject.fetch(city: 'Melbourne')
      }.to raise_error(WeatherProviderError)
    end

    it 'raises WeatherProviderError when API returns error response' do
      allow(HTTParty).to receive(:get).and_return(
        double(success?: true, parsed_response: { "cod" => "404", "message" => "city not found" })
      )

      expect {
        subject.fetch(city: 'Melbourne')
      }.to raise_error(WeatherProviderError, /API returned error/)
    end
  end
end
