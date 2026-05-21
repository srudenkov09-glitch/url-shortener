require "rails_helper"

RSpec.describe "Redirects", type: :request do
  describe "GET /:code" do
    context "valid code" do
      let!(:link) { create(:link, short_code: "redir1", original_url: "https://example.com/dest") }

      it "returns 301 with Location header set to the original_url" do
        get "/redir1"
        expect(response).to have_http_status(:moved_permanently)
        expect(response.headers["Location"]).to eq("https://example.com/dest")
      end

      it "enqueues a ClickTrackerJob with the right kwargs" do
        expect {
          get "/redir1",
              headers: { "User-Agent" => "spec-ua", "Referer" => "https://google.com" }
        }.to have_enqueued_job(ClickTrackerJob).with(
          hash_including(
            link_id: link.id,
            user_agent: "spec-ua",
            referer: "https://google.com"
          )
        )
      end
    end

    context "unknown code" do
      it "returns 404" do
        get "/nopecode"
        expect(response).to have_http_status(:not_found)
      end

      it "does not enqueue a ClickTrackerJob" do
        expect {
          get "/nopecode"
        }.not_to have_enqueued_job(ClickTrackerJob)
      end
    end

    context "expired code" do
      let!(:link) { create(:link, short_code: "expdcode", expires_at: 1.day.ago) }

      it "returns 410" do
        get "/expdcode"
        expect(response).to have_http_status(:gone)
      end

      it "does not enqueue a ClickTrackerJob" do
        expect {
          get "/expdcode"
        }.not_to have_enqueued_job(ClickTrackerJob)
      end
    end

    context "cache hot path" do
      let!(:link) { create(:link, short_code: "hot1", original_url: "https://example.com/hot") }

      around do |example|
        original = Rails.cache
        Rails.cache = ActiveSupport::Cache::MemoryStore.new
        example.run
        Rails.cache = original
      end

      it "uses the cached URL when a value is present" do
        Rails.cache.write("redirect:hot1", "https://cached.example.com/")
        get "/hot1"
        expect(response).to have_http_status(:moved_permanently)
        expect(response.headers["Location"]).to eq("https://cached.example.com/")
      end
    end
  end
end
