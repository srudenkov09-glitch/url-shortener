require "rails_helper"

RSpec.describe LinkCreator do
  describe ".call" do
    context "with valid params and no user" do
      it "creates an anonymous link" do
        result = described_class.call(params: { original_url: "https://example.com/a" })
        expect(result.success?).to be true
        expect(result.link).to be_persisted
        expect(result.link.user_id).to be_nil
        expect(result.errors).to be_nil
      end

      it "assigns a short_code equal to ShortCodeGenerator.call(link.id)" do
        result = described_class.call(params: { original_url: "https://example.com/b" })
        expect(result.link.short_code).to eq(ShortCodeGenerator.call(result.link.id))
        expect(result.link.short_code).not_to eq("pending")
      end
    end

    context "with valid params and a user" do
      it "sets user_id" do
        user = create(:user)
        result = described_class.call(params: { original_url: "https://example.com/c" }, user: user)
        expect(result.success?).to be true
        expect(result.link.user_id).to eq(user.id)
      end
    end

    context "with an invalid URL" do
      it "returns a failure Result with errors" do
        result = described_class.call(params: { original_url: "not-a-url" })
        expect(result.success?).to be false
        expect(result.link).to be_nil
        expect(result.errors).to be_present
        expect(result.errors[:original_url]).to be_present
      end

      it "does not persist a Link (transaction rolled back)" do
        expect {
          described_class.call(params: { original_url: "not-a-url" })
        }.not_to change(Link, :count)
      end
    end

    context "with a future expires_at" do
      it "persists expires_at" do
        ts = 1.day.from_now.change(usec: 0)
        result = described_class.call(params: { original_url: "https://example.com/d", expires_at: ts })
        expect(result.success?).to be true
        expect(result.link.expires_at).to be_within(1.second).of(ts)
      end
    end
  end
end
