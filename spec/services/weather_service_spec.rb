require 'rails_helper'

RSpec.describe WeatherServiceManager, type: :model do
  let(:cache) { CacheManager.new }
  let(:primary_provider) { double('primary_provider') }
  let(:secondary_provider) { double('secondary_provider') }
  let(:weather_data) { WeatherData.new(temperature_degrees: 25, wind_speed: 15) }

  subject do
    described_class.new(
      primary_provider: primary_provider,
      secondary_provider: secondary_provider,
      cache: cache
    )
  end

  describe '#fetch_weather' do
    context 'when cache is fresh' do
      it 'returns cached data without calling providers' do
        cache.write('weather:melbourne', weather_data)

        result = subject.fetch_weather

        expect(result).to eq(weather_data)
      end
    end

    context 'when primary provider succeeds' do
      it 'fetches from primary provider and caches result' do
        allow(primary_provider).to receive(:fetch).and_return(weather_data)

        result = subject.fetch_weather

        expect(result).to eq(weather_data)
        expect(primary_provider).to have_received(:fetch).with(city: 'Melbourne')
        expect(cache.fetch('weather:melbourne')).to eq(weather_data)
      end
    end

    context 'when primary provider fails but secondary succeeds' do
      it 'falls back to secondary provider' do
        allow(primary_provider).to receive(:fetch)
          .and_raise(WeatherProviderError.new('Primary failed'))
        allow(secondary_provider).to receive(:fetch).and_return(weather_data)

        result = subject.fetch_weather

        expect(result).to eq(weather_data)
        expect(primary_provider).to have_received(:fetch)
        expect(secondary_provider).to have_received(:fetch)
      end
    end

    context 'when both providers fail' do
      it 'returns stale cache if available' do
        stale_data = WeatherData.new(temperature_degrees: 20, wind_speed: 10)

        # Manually set stale (expired) data in cache
        cache.instance_variable_get(:@cache)['weather:melbourne'] = {
          data: stale_data,
          expires_at: Time.current - 10
        }

        allow(primary_provider).to receive(:fetch)
          .and_raise(WeatherProviderError.new('Primary failed'))
        allow(secondary_provider).to receive(:fetch)
          .and_raise(WeatherProviderError.new('Secondary failed'))

        result = subject.fetch_weather

        expect(result).to eq(stale_data)
      end

      it 'raises WeatherServiceError when no cache available' do
        allow(primary_provider).to receive(:fetch)
          .and_raise(WeatherProviderError.new('Primary failed'))
        allow(secondary_provider).to receive(:fetch)
          .and_raise(WeatherProviderError.new('Secondary failed'))

        expect {
          subject.fetch_weather
        }.to raise_error(WeatherServiceError, /Unable to fetch weather from all providers/)
      end
    end

    context 'with custom city parameter' do
      it 'passes city parameter to providers' do
        allow(primary_provider).to receive(:fetch).and_return(weather_data)

        subject.fetch_weather(city: 'Sydney')

        expect(primary_provider).to have_received(:fetch).with(city: 'Sydney')
      end
    end
  end
end
