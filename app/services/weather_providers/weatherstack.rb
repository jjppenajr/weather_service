module WeatherProviders
  class Weatherstack
    BASE_URL = "http://api.weatherstack.com/current".freeze
    TIMEOUT = 5

    def initialize(api_key:)
      @api_key = api_key
    end

    def fetch(city:)
      response = HTTParty.get(
        BASE_URL,
        query: { access_key: @api_key, query: city },
        timeout: TIMEOUT
      )

      raise WeatherProviderError, "API request failed" unless response.success?

      parse_response(response)
    rescue Timeout::Error, StandardError => e
      raise WeatherProviderError, "Weatherstack API error: #{e.message}"
    end

    private

    def parse_response(response)
      data = response.parsed_response

      raise WeatherProviderError, "API returned error: #{data['error']['info']}" if data["error"]

      current = data["current"]
      WeatherData.new(
        temperature_degrees: current["temperature"].to_i,
        wind_speed: current["wind_speed"].to_i
      )
    end
  end
end
