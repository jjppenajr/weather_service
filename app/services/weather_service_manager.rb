class WeatherServiceManager
  CACHE_KEY = "weather:melbourne".freeze

  def initialize(
    primary_provider: nil,
    secondary_provider: nil,
    cache: nil
  )
    @primary_provider = primary_provider || WeatherProviders::Weatherstack.new(
      api_key: ENV["WEATHERSTACK_API_KEY"]
    )
    @secondary_provider = secondary_provider || WeatherProviders::OpenWeatherMap.new(
      api_key: ENV["OPEN_WEATHER_MAP_API_KEY"]
    )
    @cache = cache || CacheManager.new
  end

  def fetch_weather(city: "Melbourne")
    # Try to return fresh cache
    cached_data = @cache.fetch(CACHE_KEY)
    return cached_data if cached_data

    # Try primary provider
    begin
      weather_data = @primary_provider.fetch(city: city)
      @cache.write(CACHE_KEY, weather_data)
      return weather_data
    rescue WeatherProviderError => e
      Rails.logger.warn("Primary provider failed: #{e.message}")
    end

    # Try secondary provider
    begin
      weather_data = @secondary_provider.fetch(city: city)
      @cache.write(CACHE_KEY, weather_data)
      return weather_data
    rescue WeatherProviderError => e
      Rails.logger.warn("Secondary provider failed: #{e.message}")
    end

    # Try to return stale cache
    stale_data = @cache.fetch_stale(CACHE_KEY)
    return stale_data if stale_data

    # All providers failed and no cache available
    raise WeatherServiceError, "Unable to fetch weather from all providers"
  end
end
