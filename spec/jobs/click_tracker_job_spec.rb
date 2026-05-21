require "rails_helper"

RSpec.describe ClickTrackerJob, type: :job do
  let(:link) { create(:link) }
  let(:payload) do
    {
      link_id: link.id,
      ip_address: "10.0.0.1",
      user_agent: "spec-agent",
      referer: "https://google.com"
    }
  end

  describe "enqueueing" do
    it "enqueues on the 'clicks' queue" do
      expect {
        described_class.perform_later(**payload)
      }.to have_enqueued_job(described_class).on_queue("clicks").with(payload)
    end
  end

  describe "#perform" do
    it "creates a Click with the supplied attributes" do
      expect {
        described_class.perform_now(**payload)
      }.to change(Click, :count).by(1)

      click = Click.last
      expect(click.link_id).to eq(link.id)
      expect(click.ip_address).to eq("10.0.0.1")
      expect(click.user_agent).to eq("spec-agent")
      expect(click.referer).to eq("https://google.com")
      expect(click.created_at).to be_present
    end

    it "increments link.clicks_count from 0 to 1" do
      expect(link.clicks_count).to eq(0)
      described_class.perform_now(**payload)
      expect(link.reload.clicks_count).to eq(1)
    end

    it "is a no-op when the link does not exist" do
      bogus = payload.merge(link_id: 999_999_999)
      expect {
        described_class.perform_now(**bogus)
      }.not_to change(Click, :count)
    end

    it "does not raise when the link does not exist" do
      bogus = payload.merge(link_id: 999_999_999)
      expect { described_class.perform_now(**bogus) }.not_to raise_error
    end
  end
end
