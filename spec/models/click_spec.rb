require "rails_helper"

RSpec.describe Click, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:link) }
  end

  describe "schema" do
    it "does not have an updated_at column" do
      expect(Click.column_names).not_to include("updated_at")
    end

    it "has an ip_address, user_agent, referer column" do
      expect(Click.column_names).to include("ip_address", "user_agent", "referer", "created_at")
    end
  end

  describe "record_timestamps" do
    it "is disabled" do
      expect(Click.record_timestamps).to be false
    end

    it "uses the created_at value supplied explicitly" do
      link = create(:link)
      ts = 2.days.ago.change(usec: 0)
      click = Click.create!(link: link, ip_address: "1.2.3.4", user_agent: "x", referer: "y", created_at: ts)
      expect(click.reload.created_at).to be_within(1.second).of(ts)
    end
  end
end
