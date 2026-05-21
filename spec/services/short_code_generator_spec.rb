require "rails_helper"

RSpec.describe ShortCodeGenerator do
  describe ".call" do
    it "encodes 0 as '0'" do
      expect(described_class.call(0)).to eq("0")
    end

    it "encodes 1 as '1'" do
      expect(described_class.call(1)).to eq("1")
    end

    it "encodes 10 as 'a'" do
      expect(described_class.call(10)).to eq("a")
    end

    it "encodes 35 as 'z'" do
      expect(described_class.call(35)).to eq("z")
    end

    it "encodes 36 as 'A'" do
      expect(described_class.call(36)).to eq("A")
    end

    it "encodes 61 as 'Z'" do
      expect(described_class.call(61)).to eq("Z")
    end

    it "encodes 62 as '10'" do
      expect(described_class.call(62)).to eq("10")
    end

    it "produces unique codes for ids 1..1000" do
      codes = (1..1000).map { |i| described_class.call(i) }
      expect(codes.uniq.size).to eq(1000)
    end

    it "produces base62-character-only output" do
      allowed = (("0".."9").to_a + ("a".."z").to_a + ("A".."Z").to_a).to_set
      (0..500).each do |i|
        described_class.call(i).each_char do |c|
          expect(allowed).to include(c), "char #{c.inspect} (id=#{i}) outside base62"
        end
      end
    end
  end
end
