require "rails_helper"

RSpec.describe "Api::V1::Links", type: :request do
  let(:user) { create(:user, password: "password123") }
  let(:token) { login_and_get_token(user) }

  describe "POST /api/v1/links" do
    context "anonymous (no auth header)" do
      it "creates a link with user_id=nil" do
        expect {
          post "/api/v1/links",
               params: { link: { original_url: "https://example.com/anon" } }.to_json,
               headers: json_headers
        }.to change(Link, :count).by(1)

        expect(response).to have_http_status(:created)
        link = Link.last
        expect(link.user_id).to be_nil
        expect(link.original_url).to eq("https://example.com/anon")
        expect(link.short_code).to be_present
      end
    end

    context "with JWT" do
      it "creates a link owned by current_user" do
        expect {
          post "/api/v1/links",
               params: { link: { original_url: "https://example.com/owned" } }.to_json,
               headers: auth_headers(token)
        }.to change(Link, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(Link.last.user_id).to eq(user.id)
      end
    end

    context "with invalid URL" do
      it "returns 422 with errors.original_url" do
        post "/api/v1/links",
             params: { link: { original_url: "not-a-url" } }.to_json,
             headers: json_headers

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_body.dig("errors", "original_url")).to be_present
      end
    end
  end

  describe "GET /api/v1/links" do
    it "returns 401 without auth" do
      get "/api/v1/links", headers: json_headers
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns only current_user's links with pagination meta" do
      mine = create_list(:link, 3, user: user)
      other_user = create(:user)
      create_list(:link, 2, user: other_user)

      get "/api/v1/links", headers: auth_headers(token)

      expect(response).to have_http_status(:ok)
      returned_ids = json_body["links"].map { |l| l["id"] }
      expect(returned_ids).to match_array(mine.map(&:id))
      expect(json_body["meta"]).to include(
        "current_page" => 1,
        "total_pages" => 1,
        "total_count" => 3
      )
    end
  end

  describe "GET /api/v1/links/:id" do
    it "returns 200 for own link" do
      link = create(:link, user: user)
      get "/api/v1/links/#{link.id}", headers: auth_headers(token)
      expect(response).to have_http_status(:ok)
      expect(json_body["id"]).to eq(link.id)
    end

    it "returns 404 for another user's link" do
      other_user = create(:user)
      other_link = create(:link, user: other_user)
      get "/api/v1/links/#{other_link.id}", headers: auth_headers(token)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/links/:id" do
    it "updates expires_at" do
      link = create(:link, user: user, expires_at: nil)
      new_ts = 3.days.from_now.change(usec: 0)

      patch "/api/v1/links/#{link.id}",
            params: { link: { expires_at: new_ts.iso8601 } }.to_json,
            headers: auth_headers(token)

      expect(response).to have_http_status(:ok)
      expect(link.reload.expires_at).to be_within(1.second).of(new_ts)
    end
  end

  describe "DELETE /api/v1/links/:id" do
    it "returns 204 and removes the link" do
      link = create(:link, user: user)
      expect {
        delete "/api/v1/links/#{link.id}", headers: auth_headers(token)
      }.to change(Link, :count).by(-1)

      expect(response).to have_http_status(:no_content)
      expect(Link.exists?(link.id)).to be false
    end
  end

  describe "GET /api/v1/links/:id/stats" do
    it "returns a stats payload" do
      link = create(:link, user: user, clicks_count: 2)
      create(:click, link: link, referer: "https://google.com")
      create(:click, link: link, referer: "https://google.com")
      create(:click, link: link, referer: "https://twitter.com")

      get "/api/v1/links/#{link.id}/stats", headers: auth_headers(token)

      expect(response).to have_http_status(:ok)
      body = json_body
      expect(body["link_id"]).to eq(link.id)
      expect(body["short_code"]).to eq(link.short_code)
      expect(body["total_clicks"]).to eq(2)
      expect(body["clicks_by_day"]).to be_a(Hash)
      expect(body["top_referers"]).to be_a(Hash)
      expect(body["top_referers"]["https://google.com"]).to eq(2)
      expect(body["top_referers"]["https://twitter.com"]).to eq(1)
    end
  end
end
