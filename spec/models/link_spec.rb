require "rails_helper"

RSpec.describe Link, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user).optional }
    it { is_expected.to have_many(:clicks).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:link) }

    it { is_expected.to validate_presence_of(:original_url) }
    it { is_expected.to validate_presence_of(:short_code) }

    it "validates short_code uniqueness" do
      create(:link, short_code: "samecode")
      dup = build(:link, short_code: "samecode")
      expect(dup).not_to be_valid
      expect(dup.errors[:short_code]).to be_present
    end

    context "original_url format" do
      it "accepts https URLs" do
        link = build(:link, original_url: "https://example.com")
        expect(link).to be_valid
      end

      it "accepts http URLs" do
        link = build(:link, original_url: "http://example.com/path?x=1")
        expect(link).to be_valid
      end

      it "rejects plain text" do
        link = build(:link, original_url: "not-a-url")
        expect(link).not_to be_valid
        expect(link.errors[:original_url]).to include("is not a valid URL")
      end

      it "rejects ftp URLs" do
        link = build(:link, original_url: "ftp://example.com/file")
        expect(link).not_to be_valid
        expect(link.errors[:original_url]).to include("is not a valid URL")
      end

      it "rejects empty string" do
        link = build(:link, original_url: "")
        expect(link).not_to be_valid
      end
    end
  end

  describe "#expired?" do
    it "returns false when expires_at is nil" do
      link = build(:link, expires_at: nil)
      expect(link.expired?).to be false
    end

    it "returns true when expires_at is in the past" do
      link = build(:link, expires_at: 1.hour.ago)
      expect(link.expired?).to be true
    end

    it "returns false when expires_at is in the future" do
      link = build(:link, expires_at: 1.hour.from_now)
      expect(link.expired?).to be false
    end
  end

  describe ".active scope" do
    it "includes links with no expires_at" do
      link = create(:link, expires_at: nil)
      expect(Link.active).to include(link)
    end

    it "includes links expiring in the future" do
      link = create(:link, expires_at: 1.day.from_now)
      expect(Link.active).to include(link)
    end

    it "excludes expired links" do
      link = create(:link, expires_at: 1.day.ago)
      expect(Link.active).not_to include(link)
    end
  end
end
