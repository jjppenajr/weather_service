# Melbourne Weather Service

HTTP service that reports Melbourne weather with automatic failover and caching.

## Prerequisites

- Ruby 3.3.4
- PostgreSQL 13+
- Bundler

## Setup

```bash
# Install dependencies
bundle install

# Create database
rails db:create

# Set environment variables
export WEATHERSTACK_API_KEY="your_weatherstack_api_key"
export OPEN_WEATHER_MAP_API_KEY="your_openweathermap_api_key"
```

Get API keys from:
- Weatherstack: https://weatherstack.com/
- OpenWeatherMap: https://openweathermap.org/api

## Running

```bash
rails server -p 8080
```

## Usage

```bash
# Default (Melbourne)
curl "http://localhost:8080/v1/weather"

# Specific city
curl "http://localhost:8080/v1/weather?city=Sydney"
```

Response:
```json
{
  "temperature_degrees": 25,
  "wind_speed": 15
}
```

## Testing

### RSpec Tests

```bash
bundle exec rspec
```

All 24 tests pass with 0 failures.

### Postman Tests

1. Import `weather_service.postman_collection.json` into Postman
2. Run the collection to test:
   - All Australian cities (Melbourne, Sydney, Brisbane, Perth, Adelaide, Hobart, Canberra)
   - Cache behavior
   - Response format validation
   - Error handling
   - Invalid requests

Each request includes automated test assertions.

## Features

- Dual provider integration (Weatherstack primary, OpenWeatherMap failover)
- 3-second cache with stale data fallback
- Automatic failover without customer impact
- Comprehensive test coverage

## Architecture

- Service layer pattern with provider adapters
- In-memory caching (can be swapped with Redis)
- Clean separation of concerns following SOLID principles

See `IMPLEMENTATION.md` for detailed architecture and design decisions.
