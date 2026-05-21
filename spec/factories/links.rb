FactoryBot.define do
  factory :link do
    original_url { "https://example.com/#{SecureRandom.hex(4)}" }
    sequence(:short_code) { |n| "code#{n}" }
    expires_at { nil }
    user { nil }

    trait :with_user do
      association :user
    end

    trait :expired do
      expires_at { 1.day.ago }
    end

    trait :future do
      expires_at { 1.day.from_now }
    end
  end
end
