class WeatherData
  attr_reader :temperature_degrees, :wind_speed

  def initialize(temperature_degrees:, wind_speed:)
    @temperature_degrees = temperature_degrees
    @wind_speed = wind_speed
  end

  def to_h
    {
      temperature_degrees: temperature_degrees,
      wind_speed: wind_speed
    }
  end
end
