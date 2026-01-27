require 'rails_helper'

RSpec.describe CacheManager, type: :model do
  subject { described_class.new }

  describe '#write and #fetch' do
    it 'stores and retrieves data within TTL' do
      weather_data = WeatherData.new(temperature_degrees: 25, wind_speed: 15)

      subject.write('weather:melbourne', weather_data)
      result = subject.fetch('weather:melbourne')

      expect(result).to eq(weather_data)
    end

    it 'returns nil for non-existent key' do
      expect(subject.fetch('missing_key')).to be_nil
    end

    it 'returns nil after TTL expires' do
      weather_data = WeatherData.new(temperature_degrees: 25, wind_speed: 15)
      cache = CacheManager.new(ttl: 0.1)

      cache.write('weather:melbourne', weather_data)
      sleep(0.2)

      expect(cache.fetch('weather:melbourne')).to be_nil
    end
  end

  describe '#fetch_stale' do
    it 'returns stale data even after expiration' do
      weather_data = WeatherData.new(temperature_degrees: 25, wind_speed: 15)
      cache = CacheManager.new(ttl: 0.1)

      cache.write('weather:melbourne', weather_data)
      sleep(0.2)

      stale_data = cache.fetch_stale('weather:melbourne')
      expect(stale_data).to eq(weather_data)
    end

    it 'returns nil for non-existent stale data' do
      expect(subject.fetch_stale('missing_key')).to be_nil
    end
  end

  describe '#clear' do
    it 'clears all cache entries' do
      weather_data = WeatherData.new(temperature_degrees: 25, wind_speed: 15)

      subject.write('weather:melbourne', weather_data)
      subject.clear

      expect(subject.fetch('weather:melbourne')).to be_nil
      expect(subject.fetch_stale('weather:melbourne')).to be_nil
    end
  end
end
