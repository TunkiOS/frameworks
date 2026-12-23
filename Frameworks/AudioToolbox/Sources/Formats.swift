import AudioToolboxPrivate
import Foundation

/// The value of a property of the formats, for what the caller says it is about.
private func value(_ property: UInt32, _ specifier: [UInt8]) throws -> PropertyValue {
    func word() throws -> UInt32 { try plain(specifier, or: AudioError("!spc")) }
    func layout() throws -> ChannelLayout { try ChannelLayout(specifier) }
    func named(_ name: String?) throws -> PropertyValue {
        guard let name else { throw AudioError("!fmt") }
        return .object(name as CFString)
    }
    /// The settings of AAC from the descriptor of its stream.
    func settings() throws -> (object: Int, sampleRate: Double, channels: Int) {
        guard let settings = CodecSettings.settings(inDescriptor: specifier).flatMap(CodecSettings.aac) else { throw AudioError("!fmt") }
        return settings
    }
    switch text(of: property) {
    case "fvbr", "fexf": return .word(try FormatCatalog.isVariable(StreamFormat(specifier)) ? 1 : 0)
    case "fdep", "cryp":
        _ = try FormatCatalog.isVariable(StreamFormat(specifier))
        return .word(0)
    case "acof": return .words(FormatCatalog.encodable)
    case "acif": return .words(FormatCatalog.decodable)
    case "fnam": return .object(try FormatCatalog.name(StreamFormat(specifier)) as CFString)
    case "aebr": return .ranges(try FormatCatalog.bitRates(word()))
    case "aesr": return .ranges(try FormatCatalog.sampleRates(word()))
    case "aven", "avde":
        let id = try word(), isEncoder = text(of: property) == "aven"
        let isThere = (isEncoder ? FormatCatalog.encodable : FormatCatalog.decodable).contains(id) && id != StreamFormat.linearPCM
        return .bytes(isThere ? raw(AudioClassDescription(mType: code(isEncoder ? "aenc" : "adec"), mSubType: id, mManufacturer: code("appl"))) : [])
    case "flst":
        let info: AudioFormatInfo = try plain(specifier, or: AudioError("!spc"))
        let format = try FormatCatalog.completed(StreamFormat(info.mASBD))
        return .bytes(raw(AudioFormatListItem(mASBD: format.description, mChannelLayoutTag: ChannelLayout.usual(channels: Int(format.channels)).tag)))
    case "fpfl":
        let count = specifier.count / MemoryLayout<AudioFormatListItem>.stride
        guard count > 0 else { throw AudioError("!spc") }
        for index in 0..<count {
            let item: AudioFormatListItem = try plain(Array(specifier[(index * MemoryLayout<AudioFormatListItem>.stride)...]))
            if FormatCatalog.decodable.contains(item.mASBD.mFormatID) { return .word(UInt32(index)) }
        }
        throw AudioError.format
    case "essd":
        let found = try settings()
        return .bytes(raw(try FormatCatalog.completed(StreamFormat(found.sampleRate, code("aac "), channels: UInt32(found.channels))).description))
    case "escl": return .bytes(ChannelLayout.usual(channels: try settings().channels).bytes())
    case "bmtg":
        guard let bitmap = ChannelLayout(tag: try word()).asBitmap else { throw AudioError.format }
        return .word(bitmap)
    case "nchm": return .word(UInt32(try layout().channels))
    case "vacl": 
        guard try layout().resolved != nil else { throw AudioError("!fmt") }
        return .bytes([])
    case "cheq":
        // Two layouts by their addresses.
        let both: (UnsafePointer<AudioChannelLayout>?, UnsafePointer<AudioChannelLayout>?) = try plain(specifier, or: AudioError("!spc"))
        guard let one = both.0, let other = both.1 else { throw AudioError("!spc") }
        return .word(ChannelLayout(one).isEquivalent(to: ChannelLayout(other)) ? 1 : 0)
    case "cmpl":
        let tag = try word()
        guard let labels = ChannelLayout(tag: tag).resolved else { throw AudioError("!fmt") }
        return .bytes(ChannelLayout(tag: tag, labels: labels).bytes())
    case "cmpb": return .bytes(ChannelLayout(tag: 0, labels: ChannelLayout(tag: ChannelLayout.usesBitmap, bitmap: try word()).resolved ?? []).bytes(isShort: true))
    case "cmpt":
        guard let tag = try layout().asTag else { throw AudioError("!fmt") }
        return .word(tag)
    case "lonm": return try named(layout().name(isSimple: false))
    case "lsnm": return try named(layout().name(isSimple: true))
    case "cnam": return try named(ChannelLabel.name(word()))
    case "csnm": return try named(ChannelLabel.shortName(word()))
    case "tagc": return .words(ChannelLayout.tags(channels: Int(try word())))
    case "chmp":
        let both: (UnsafePointer<AudioChannelLayout>?, UnsafePointer<AudioChannelLayout>?) = try plain(specifier, or: AudioError("!spc"))
        guard let from = both.0.flatMap({ ChannelLayout($0).resolved }), let to = both.1.flatMap({ ChannelLayout($0).resolved }) else { throw AudioError("!fmt") }
        return .bytes(to.flatMap { label in raw(Int32(from.firstIndex(of: label) ?? -1)) })
    case "id3s":
        // The head of a tag (https://id3.org/id3v2.4.0-structure): seven bits in each byte of the size, and perhaps a foot.
        guard specifier.count >= 10, specifier.starts(with: Array("ID3".utf8)) else { throw AudioError("!fmt") }
        return .word(specifier[6..<10].reduce(0) { $0 << 7 | UInt32($1 & 0x7f) } + (specifier[5] & 0x10 != 0 ? 20 : 10))
    default: throw AudioError("prop")
    }
}

@_cdecl("AudioFormatGetPropertyInfo")
public func formatPropertyInfo(_ property: UInt32, _ specifierSize: UInt32, _ specifier: UnsafeRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        // How large these are doesn't depend on what they are about.
        switch text(of: property) {
        case "fmti": size?.pointee = 40
        case "fvbr", "fexf", "fdep", "cryp", "fpfl", "bmtg", "nchm", "cheq", "cmpt", "id3s": size?.pointee = 4
        case "fnam", "lonm", "lsnm", "cnam", "csnm": size?.pointee = 8
        default: size?.pointee = UInt32(try value(property, bytes(specifier, specifierSize)).size)
        }
    }
}

@_cdecl("AudioFormatGetProperty")
public func formatProperty(_ property: UInt32, _ specifierSize: UInt32, _ specifier: UnsafeRawPointer?, _ size: UnsafeMutablePointer<UInt32>?, _ data: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard text(of: property) == "fmti" else {
            let value = try value(property, bytes(specifier, specifierSize))
            if value.size == 0 {
                size?.pointee = 0
                return
            }
            // QUIRK: the lists of formats are given only for the size they have, not for a larger one. Seen on macOS 27.0; `testFormatLists` in
            // Tests/main.m has it.
            return try value.give(size, data, isExact: ["acof", "acif"].contains(text(of: property)))
        }
        // The description in the value is the one that is asked about, and a cookie may say more of it.
        guard let size, let data else { throw AudioError.parameter }
        guard size.pointee >= 40 else { throw AudioError.badSize }
        var format = StreamFormat(data.loadUnaligned(as: AudioStreamBasicDescription.self))
        if format.formatID == code("aac "), let found = CodecSettings.settings(inDescriptor: bytes(specifier, specifierSize)).flatMap(CodecSettings.aac) {
            (format.sampleRate, format.channels) = (found.sampleRate, UInt32(found.channels))
        }
        try PropertyValue.bytes(raw(try FormatCatalog.completed(format).description)).give(size, data)
    }
}
