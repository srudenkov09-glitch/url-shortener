require "rails_helper"

RSpec.describe "Full happy-path flow", type: :request do
  it "registers, logs in, creates link, redirects, sees stats, logs out, gets 401" do
    # 1. Register
    post "/api/v1/auth/register",
         params: { user: { email: "flow@example.com", password: "password123" } }.to_json,
         headers: json_headers
    expect(response).to have_http_status(:created)

    # 2. Login -> grab Authorization header
    post "/api/v1/auth/login",
         params: { user: { email: "flow@example.com", password: "password123" } }.to_json,
         headers: json_headers
    expect(response).to have_http_status(:ok)
    token = response.headers["Authorization"]
    expect(token).to start_with("Bearer ")

    # 3. Create a link with JWT
    post "/api/v1/links",
         params: { link: { original_url: "https://example.com/flow-target" } }.to_json,
         headers: auth_headers(token)
    expect(response).to have_http_status(:created)
    link_id    = json_body["id"]
    short_code = json_body["short_code"]
    expect(short_code).to be_present

    # 4. GET /<short_code> -> 301 AND the queued ClickTrackerJob actually runs
    perform_enqueued_jobs do
      get "/#{short_code}", headers: { "Referer" => "https://google.com", "User-Agent" => "flow-ua" }
    end
    expect(response).to have_http_status(:moved_permanently)
    expect(response.headers["Location"]).to eq("https://example.com/flow-target")

    # 5. Stats: total_clicks == 1
    get "/api/v1/links/#{link_id}/stats", headers: auth_headers(token)
    expect(response).to have_http_status(:ok)
    expect(json_body["total_clicks"]).to eq(1)

    # 6. Logout
    delete "/api/v1/auth/logout", headers: auth_headers(token)
    expect(response).to have_http_status(:no_content)

    # 7. Same token -> 401
    get "/api/v1/links", headers: auth_headers(token)
    expect(response).to have_http_status(:unauthorized)
  end
end
