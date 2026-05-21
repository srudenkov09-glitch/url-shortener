require "rails_helper"

RSpec.describe "Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "creates a user with valid data and returns 201 with id and email" do
      expect {
        post "/api/v1/auth/register",
             params: { user: { email: "new@example.com", password: "password123" } }.to_json,
             headers: json_headers
      }.to change(User, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_body.dig("user", "id")).to be_a(Integer)
      expect(json_body.dig("user", "email")).to eq("new@example.com")
    end

    it "returns 422 for malformed email" do
      post "/api/v1/auth/register",
           params: { user: { email: "not-an-email", password: "password123" } }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(json_body["errors"]).to be_present
    end

    it "returns 422 for password too short" do
      post "/api/v1/auth/register",
           params: { user: { email: "shortpw@example.com", password: "abc" } }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(json_body["errors"]["password"]).to be_present
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, email: "login@example.com", password: "password123") }

    it "returns 200 and an Authorization Bearer header on success" do
      post "/api/v1/auth/login",
           params: { user: { email: "login@example.com", password: "password123" } }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.headers["Authorization"]).to be_present
      expect(response.headers["Authorization"]).to start_with("Bearer ")
    end

    it "returns 401 for wrong password" do
      post "/api/v1/auth/login",
           params: { user: { email: "login@example.com", password: "wrongpass" } }.to_json,
           headers: json_headers

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    let!(:user) { create(:user, email: "logout@example.com", password: "password123") }

    it "returns 204 on successful logout" do
      token = login_and_get_token(user)
      delete "/api/v1/auth/logout", headers: auth_headers(token)
      expect(response).to have_http_status(:no_content)
    end

    it "invalidates the JWT (subsequent requests with same token return 401)" do
      token = login_and_get_token(user)
      delete "/api/v1/auth/logout", headers: auth_headers(token)
      expect(response).to have_http_status(:no_content)

      get "/api/v1/links", headers: auth_headers(token)
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
