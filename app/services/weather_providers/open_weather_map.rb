module WeatherProviders
  class OpenWeatherMap
    BASE_URL = "http://api.openweathermap.org/data/2.5/weather".freeze
    TIMEOUT = 5

    def initialize(api_key:)
      @api_key = api_key
    end

    def fetch(city:)
      response = HTTParty.get(
        BASE_URL,
        query: { q: "#{city},AU", appid: @api_key },
        timeout: TIMEOUT
      )

      raise WeatherProviderError, "API request failed" unless response.success?

      parse_response(response)
    rescue Timeout::Error, StandardError => e
      raise WeatherProviderError, "OpenWeatherMap API error: #{e.message}"
    end

    private

    def parse_response(response)
      data = response.parsed_response

      raise WeatherProviderError, "API returned error: #{data['message']}" if data["cod"].to_i >= 400

      main = data["main"]
      wind = data["wind"]

      WeatherData.new(
        temperature_degrees: (main["temp"] - 273.15).round.to_i,
        wind_speed: wind["speed"].round.to_i
      )
    end
  end
end
