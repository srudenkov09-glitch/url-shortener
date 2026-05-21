require "rails_helper"

RSpec.describe RedirectResolver do
  # Test env uses :null_store. Swap to MemoryStore for cache assertions.
  around do |example|
    original = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
    example.run
    Rails.cache = original
  end

  describe ".call" do
    context "cache miss + link exists" do
      it "returns :ok with the link's original_url" do
        link = create(:link, short_code: "abc123", original_url: "https://example.com/x")
        result = described_class.call("abc123")
        expect(result.status).to eq(:ok)
        expect(result.url).to eq("https://example.com/x")
        expect(result.link).to eq(link)
      end

      it "writes the cache key redirect:<code> with original_url" do
        create(:link, short_code: "abc456", original_url: "https://example.com/y")
        described_class.call("abc456")
        expect(Rails.cache.read("redirect:abc456")).to eq("https://example.com/y")
      end

      it "writes with a 1.hour TTL" do
        create(:link, short_code: "abc789", original_url: "https://example.com/z")
        expect(Rails.cache).to receive(:write).with(
          "redirect:abc789",
          "https://example.com/z",
          hash_including(expires_in: 1.hour)
        )
        described_class.call("abc789")
      end
    end

    context "cache hit" do
      it "returns :ok using the cached URL value" do
        link = create(:link, short_code: "hot1", original_url: "https://example.com/real")
        Rails.cache.write("redirect:hot1", "https://cached.example.com/")
        result = described_class.call("hot1")
        expect(result.status).to eq(:ok)
        expect(result.url).to eq("https://cached.example.com/")
        expect(result.link).to eq(link)
      end
    end

    context "link not found" do
      it "returns :not_found (cache miss)" do
        result = described_class.call("missing")
        expect(result.status).to eq(:not_found)
        expect(result.url).to be_nil
        expect(result.link).to be_nil
      end

      it "returns :not_found (cache hit but DB row gone)" do
        Rails.cache.write("redirect:ghost", "https://example.com/old")
        result = described_class.call("ghost")
        expect(result.status).to eq(:not_found)
      end
    end

    context "link expired" do
      it "returns :gone (cache miss)" do
        link = create(:link, short_code: "expd1", expires_at: 1.hour.ago)
        result = described_class.call("expd1")
        expect(result.status).to eq(:gone)
        expect(result.link).to eq(link)
      end

      it "returns :gone (cache hit)" do
        link = create(:link, short_code: "expd2", expires_at: 1.hour.ago)
        Rails.cache.write("redirect:expd2", link.original_url)
        result = described_class.call("expd2")
        expect(result.status).to eq(:gone)
      end
    end
  end
end
