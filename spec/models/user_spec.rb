require "rails_helper"

RSpec.describe User, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:links).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:user) }

    it "is valid with valid attributes" do
      expect(subject).to be_valid
    end

    it "is invalid without an email" do
      subject.email = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:email]).to be_present
    end

    it "is invalid with a malformed email" do
      subject.email = "not-an-email"
      expect(subject).not_to be_valid
      expect(subject.errors[:email]).to be_present
    end

    it "is invalid with a duplicate email" do
      create(:user, email: "dup@example.com")
      duplicate = build(:user, email: "dup@example.com")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to be_present
    end

    it "is invalid with a short password (less than 6 chars)" do
      subject.password = "abc"
      expect(subject).not_to be_valid
      expect(subject.errors[:password]).to be_present
    end

    it "is valid with a 6+ char password" do
      subject.password = "abcdef"
      expect(subject).to be_valid
    end
  end

  describe "jti (JTIMatcher)" do
    it "is automatically populated on create when blank" do
      user = User.new(email: "jti@example.com", password: "password123")
      user.save!
      expect(user.jti).to be_present
    end

    it "is unique across users" do
      u1 = create(:user)
      u2 = create(:user)
      expect(u1.jti).not_to eq(u2.jti)
    end
  end
end
