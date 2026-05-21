source "https://rubygems.org"

gem "rails", "~> 8.1.2"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"

gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false

# Background jobs + cache + direct Redis access
gem "sidekiq", "~> 7.3"
gem "redis", "~> 5.3"

# Auth: Devise + JWT for stateless API
gem "devise", "~> 4.9"
gem "devise-jwt", "~> 0.12"

# Pagination
gem "kaminari", "~> 1.2"

# CORS for API
gem "rack-cors", "~> 2.0"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "rspec-rails", "~> 7.0"
  gem "factory_bot_rails", "~> 6.4"
  gem "faker", "~> 3.4"
  gem "rubocop-rails-omakase", require: false
  gem "rubocop-rspec", require: false
end

group :test do
  gem "simplecov", require: false
  gem "shoulda-matchers", "~> 6.4"
  gem "database_cleaner-active_record"
end
