/// The settings of an AAC decoder in the descriptor that movies and audio converters keep them in (ISO/IEC 14496-1).
public enum SoundCookie {
    private static func descriptor(_ tag: UInt8, _ content: [UInt8]) -> [UInt8] {
        // The length has seven bits in each of four bytes, as writers commonly fill it.
        [tag] + [21, 14, 7].map { UInt8(content.count >> $0 & 0x7F) | 0x80 } + [UInt8(content.count & 0x7F)] + content
    }
    public static func descriptor(for settings: [UInt8]) -> [UInt8] {
        // The kind is AAC, in a stream of sound. The buffer and the rates may be zero.
        let decoder: [UInt8] = [0x40, 0x15] + [UInt8](repeating: 0, count: 11) + descriptor(5, settings)
        return descriptor(3, [0, 0, 0] + descriptor(4, decoder) + descriptor(6, [2]))
    }
    /// The settings in a descriptor, or what was given if it isn't one.
    public static func settings(of cookie: [UInt8]) -> [UInt8] {
        var place = 0
        func open(_ tag: UInt8) -> Int? {
            guard place < cookie.count, cookie[place] == tag else { return nil }
            var length = 0
            place += 1
            for _ in 0..<4 {
                guard place < cookie.count else { return nil }
                let byte = cookie[place]
                place += 1
                length = length << 7 | Int(byte & 0x7F)
                if byte & 0x80 == 0 { break }
            }
            return length
        }
        // A settings record begins with five bits of the kind, which three never is alone.
        if open(3) != nil, place + 3 <= cookie.count {
            let flags = cookie[place + 2]
            place += 3
            if flags & 0x80 != 0 { place += 2 }
            if flags & 0x40 != 0, place < cookie.count { place += 1 + Int(cookie[place]) }
            if flags & 0x20 != 0 { place += 2 }
        } else {
            place = 0
        }
        guard open(4) != nil else { return cookie }
        place += 13
        guard let length = open(5), place + length <= cookie.count else { return cookie }
        return Array(cookie[place..<place + length])
    }
}
