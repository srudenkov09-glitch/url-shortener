class RedirectResolver
  Result = Struct.new(:status, :url, :link, keyword_init: true)

  CACHE_TTL = 1.hour

  def initialize(code)
    @code = code
  end

  def self.call(code)
    new(code).call
  end

  def call
    cached_url = Rails.cache.read(cache_key)
    if cached_url
      link = Link.find_by(short_code: @code)
      return Result.new(status: :not_found, url: nil, link: nil) unless link
      return Result.new(status: :gone, url: nil, link: link) if link.expired?
      return Result.new(status: :ok, url: cached_url, link: link)
    end

    link = Link.find_by(short_code: @code)
    return Result.new(status: :not_found, url: nil, link: nil) unless link
    return Result.new(status: :gone, url: nil, link: link) if link.expired?

    Rails.cache.write(cache_key, link.original_url, expires_in: CACHE_TTL)
    Result.new(status: :ok, url: link.original_url, link: link)
  end

  private

  def cache_key
    "redirect:#{@code}"
  end
end
