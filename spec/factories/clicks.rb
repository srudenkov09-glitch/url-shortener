FactoryBot.define do
  factory :click do
    association :link
    ip_address { "127.0.0.1" }
    user_agent { "test" }
    referer { "https://google.com" }
    created_at { Time.current }
  end
end
