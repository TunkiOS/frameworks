/// What an ICC profile calls itself, from its description (ICC.1, "profileDescriptionTag").
public func profileName(_ profile: [UInt8]) -> String? {
    let data = ByteCursor(profile)
    guard let count = data.long(128), count <= 256 else { return nil }
    guard let entry = (0..<count).map({ 132 + $0 * 12 }).first(where: { data.has("desc", at: $0) }), let start = data.long(entry + 4) else { return nil }
    if data.has("desc", at: start) { return data.long(start + 8).flatMap { data.slice(start + 12, $0) }?.decodedText }
    guard data.has("mluc", at: start), let texts = data.long(start + 8), texts > 0, texts <= 256, let size = data.long(start + 12) else { return nil }
    let places = (0..<texts).map { start + 16 + $0 * size }
    let place = places.first { data.has("en", at: $0) } ?? places[0]
    guard let length = data.long(place + 4), let offset = data.long(place + 8), let bytes = data.slice(start + offset, length) else { return nil }
    return String(decoding: stride(from: 0, to: bytes.count - 1, by: 2).map { UInt16(bytes[$0]) << 8 | UInt16(bytes[$0 + 1]) }.prefix { $0 != 0 }, as: UTF16.self)
}
