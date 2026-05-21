class ShortCodeGenerator
  ALPHABET = ("0".."9").to_a + ("a".."z").to_a + ("A".."Z").to_a
  BASE = ALPHABET.size

  def initialize(id)
    @id = id
  end

  def self.call(id)
    new(id).call
  end

  def call
    return ALPHABET[0] if @id.zero?

    n = @id
    chars = []
    while n.positive?
      chars.unshift(ALPHABET[n % BASE])
      n /= BASE
    end
    chars.join
  end
end
