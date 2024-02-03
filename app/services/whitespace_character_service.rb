# app/services/whitespace_character_service.rb

class WhitespaceCharacterService
  WHITESPACE = {
    "SPACE" => "\x20",
    "NO-BREAK SPACE" => "\xC2\xA0",
    "OGHAM SPACE MARK" => "\xE1\x9A\x80",
    "EN QUAD" => "\xE2\x80\x80",
    "EM QUAD" => "\xE2\x80\x81",
    "EN SPACE" => "\xE2\x80\x82",
    "EM SPACE" => "\xE2\x80\x83",
    "THREE-PER-EM SPACE" => "\xE2\x80\x84",
    "FOUR-PER-EM SPACE" => "\xE2\x80\x85",
    "SIX-PER-EM SPACE" => "\xE2\x80\x86",
    "FIGURE SPACE" => "\xE2\x80\x87",
    "PUNCTUATION SPACE" => "\xE2\x80\x88",
    "THIN SPACE" => "\xE2\x80\x89",
    "HAIR SPACE" => "\xE2\x80\x8A",
    "ZERO WIDTH SPACE" => "\xE2\x80\x8B",
    "NARROW NO-BREAK SPACE" => "\xE2\x80\xAF",
    "MEDIUM MATHEMATICAL SPACE" => "\xE2\x81\x9F",
    "IDEOGRAPHIC SPACE" => "\xE3\x80\x80"
  }.freeze

  def self.character(name)
    WHITESPACE[name]
  end
end
