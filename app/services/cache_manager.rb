class CacheManager
  DEFAULT_TTL = 3 # seconds

  def initialize(ttl: DEFAULT_TTL)
    @ttl = ttl
    @cache = {}
  end

  def fetch(key)
    cached_entry = @cache[key]
    return nil unless cached_entry

    if Time.current < cached_entry[:expires_at]
      cached_entry[:data]
    else
      nil
    end
  end

  def write(key, value)
    @cache[key] = {
      data: value,
      expires_at: Time.current + @ttl
    }
  end

  def fetch_stale(key)
    cached_entry = @cache[key]
    return nil unless cached_entry

    cached_entry[:data]
  end

  def clear
    @cache.clear
  end
end
