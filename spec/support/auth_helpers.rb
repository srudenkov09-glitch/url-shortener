module AuthHelpers
  # Performs a real login over HTTP and returns the Bearer token string.
  def login_and_get_token(user, password: "password123")
    post "/api/v1/auth/login",
         params: { user: { email: user.email, password: password } }.to_json,
         headers: { "Content-Type" => "application/json", "Accept" => "application/json" }
    response.headers["Authorization"]
  end

  def auth_headers(token)
    {
      "Authorization" => token,
      "Content-Type" => "application/json",
      "Accept" => "application/json"
    }
  end

  def json_headers
    {
      "Content-Type" => "application/json",
      "Accept" => "application/json"
    }
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
