/// What a channel is, as the numbers that Core Audio labels them with.
public enum ChannelLabel {
    private static let names: [UInt32: (name: String?, short: String)] = [
        0: ("Unused", "_"), 1: ("Left", "L"), 2: ("Right", "R"), 3: ("Center", "C"), 4: ("LFE Screen", "LFE"), 5: ("Left Surround", "Ls"), 6: ("Right Surround", "Rs"),
        7: ("Left Center", "Lc"), 8: ("Right Center", "Rc"), 9: ("Center Surround", "Cs"), 10: ("Left Surround Direct", "Lsd"), 11: ("Right Surround Direct", "Rsd"),
        12: ("Top Center Surround", "Ts"), 13: ("Vertical Height Left", "Vhl"), 14: ("Vertical Height Center", "Vhc"), 15: ("Vertical Height Right", "Vhr"),
        16: ("Top Back Left", "Tbl"), 17: ("Top Back Center", "Tbc"), 18: ("Top Back Right", "Tbr"), 33: ("Rear Surround Left", "Rls"), 34: ("Rear Surround Right", "Rrs"),
        35: ("Left Wide", "Lw"), 36: ("Right Wide", "Rw"), 37: ("LFE2", "LFE2"), 38: ("Left Total", "Lt"), 39: ("Right Total", "Rt"), 40: ("Hearing Impaired", "HI"),
        41: ("Narration", "VI-N"), 42: ("Mono", "Mono"), 43: ("Dialog Centric Mix", "Dlg"), 44: ("Center Surround Direct", "Csd"), 45: ("Haptic", "Haptic"),
        49: ("Left Top Middle", "Ltm"), 51: ("Right Top Middle", "Rtm"), 52: ("Left Top Rear", "Ltr"), 53: ("Center Top Rear", "Ctr"), 54: ("Right Top Rear", "Rtr"),
        200: (nil, "W"), 201: (nil, "X"), 202: (nil, "Y"), 203: (nil, "Z"),
    ]
    public static let mono: UInt32 = 42, discrete: UInt32 = 1 << 16
    public static func name(_ label: UInt32) -> String? { names[label]?.name }
    public static func shortName(_ label: UInt32) -> String? { names[label]?.short }
    static func isLowFrequency(_ label: UInt32) -> Bool { label == 4 || label == 37 }
}

/// Which channel is where: what a tag, a bitmap or a list of labels stands for.
public struct ChannelLayout: Equatable, Sendable {
    public static let usesDescriptions: UInt32 = 0, usesBitmap: UInt32 = 1 << 16
    public static let mono: UInt32 = 100 << 16 | 1, stereo: UInt32 = 101 << 16 | 2
    private static let discreteInOrder: UInt32 = 147, unknown: UInt32 = 0xffff

    public var tag: UInt32, bitmap: UInt32, labels: [UInt32]
    public init(tag: UInt32, bitmap: UInt32 = 0, labels: [UInt32] = []) { (self.tag, self.bitmap, self.labels) = (tag, bitmap, labels) }

    /// The upper halves of the tags, and the channels in their order.
    private static let table: [(UInt32, [UInt32])] = [
        (100, [42]), (101, [1, 2]), (102, [301, 302]), (103, [38, 39]), (104, [204, 205]), (105, [206, 207]), (106, [208, 209]), (107, [200, 201, 202, 203]),
        (108, [1, 2, 5, 6]), (109, [1, 2, 5, 6, 3]), (110, [1, 2, 5, 6, 3, 9]), (111, [1, 2, 5, 6, 3, 9, 35, 36]), (112, [1, 2, 5, 6, 13, 15, 52, 54]),
        (113, [1, 2, 3]), (114, [3, 1, 2]), (115, [1, 2, 3, 9]), (116, [3, 1, 2, 9]), (117, [1, 2, 3, 5, 6]), (118, [1, 2, 5, 6, 3]), (119, [1, 3, 2, 5, 6]),
        (120, [3, 1, 2, 5, 6]), (121, [1, 2, 3, 4, 5, 6]), (122, [1, 2, 5, 6, 3, 4]), (123, [1, 3, 2, 5, 6, 4]), (124, [3, 1, 2, 5, 6, 4]),
        (125, [1, 2, 3, 4, 5, 6, 9]), (126, [1, 2, 3, 4, 5, 6, 7, 8]), (127, [3, 7, 8, 1, 2, 5, 6, 4]), (128, [1, 2, 3, 4, 5, 6, 33, 34]),
        (129, [1, 2, 5, 6, 3, 4, 7, 8]), (130, [1, 2, 3, 4, 5, 6, 38, 39]), (131, [1, 2, 9]), (132, [1, 2, 5, 6]), (133, [1, 2, 4]), (134, [1, 2, 4, 9]),
        (135, [1, 2, 4, 5, 6]), (136, [1, 2, 3, 4]), (137, [1, 2, 3, 4, 9]), (138, [1, 2, 5, 6, 4]), (139, [1, 2, 5, 6, 3, 9]), (140, [1, 2, 5, 6, 3, 33, 34]),
        (141, [3, 1, 2, 5, 6, 9]), (142, [3, 1, 2, 5, 6, 9, 4]), (143, [3, 1, 2, 5, 6, 33, 34]), (144, [3, 1, 2, 5, 6, 33, 34, 9]), (148, [1, 2, 5, 6, 3, 7, 8]),
        (183, [3, 1, 2, 5, 6, 33, 34, 4]), (184, [3, 1, 2, 5, 6, 4, 13, 15]), (185, [1, 2, 33, 34]), (186, [1, 2, 3, 33, 34]), (187, [1, 2, 3, 4, 33, 34]),
        (188, [1, 2, 3, 4, 9, 5, 6]), (189, [1, 2, 3, 4, 33, 34, 5, 6]),
    ]

    public var channels: Int {
        switch tag {
        case Self.usesDescriptions: labels.count
        case Self.usesBitmap: bitmap.nonzeroBitCount
        default: Int(tag & 0xffff)
        }
    }
    /// The channels in their order. Nil for a tag that says only how many there are, or that nothing here knows.
    public var resolved: [UInt32]? {
        switch tag {
        case Self.usesDescriptions: labels
        case Self.usesBitmap: (0..<18).filter { bitmap >> $0 & 1 != 0 }.map { $0 + 1 }
        case _ where tag >> 16 == Self.discreteInOrder: (0..<(tag & 0xffff)).map { ChannelLabel.discrete + $0 }
        default: Self.table.first { $0.0 == tag >> 16 && $0.1.count == Int(tag & 0xffff) }?.1
        }
    }
    /// The bits for the channels, if they are in the order that the bits have.
    public var asBitmap: UInt32? {
        guard let labels = resolved else { return nil }
        if labels == [ChannelLabel.mono] { return 4 }
        guard !labels.isEmpty, labels.allSatisfy({ (1...18).contains($0) }), zip(labels, labels.dropFirst()).allSatisfy({ $0 < $1 }) else { return nil }
        return labels.reduce(0) { $0 | 1 << ($1 - 1) }
    }
    /// The tag for the channels, if there is one.
    public var asTag: UInt32? {
        guard tag == Self.usesDescriptions || tag == Self.usesBitmap else { return tag }
        guard let labels = resolved else { return nil }
        if labels == [3] { return Self.mono }
        return Self.table.first { $0.1 == labels }.map { $0.0 << 16 | UInt32($0.1.count) }
    }
    /// The tags of layouts with as many channels.
    public static func tags(channels: Int) -> [UInt32] {
        table.filter { $0.1.count == channels }.map { $0.0 << 16 | UInt32(channels) }
    }
    public func isEquivalent(to other: ChannelLayout) -> Bool {
        guard let mine = resolved, let theirs = other.resolved else { return tag == other.tag && bitmap == other.bitmap }
        return mine == theirs || (asBitmap != nil && asBitmap == other.asBitmap)
    }

    /// What to call the layout, with its channels or without.
    public func name(isSimple: Bool) -> String? {
        if tag >> 16 == Self.discreteInOrder { return "\(tag & 0xffff) Discrete Channels" }
        guard let labels = resolved, !labels.isEmpty else { return nil }
        let list = "(" + labels.map { ChannelLabel.shortName($0) ?? "?" }.joined(separator: " ") + ")"
        switch asTag.map({ $0 >> 16 }) {
        case 100: return "Mono"
        case 101: return isSimple ? "Stereo" : "Stereo (L R)"
        case 102: return isSimple ? "Stereo" : "Stereo Headphones"
        case 103: return isSimple ? "Matrix Stereo" : "Matrix Stereo " + list
        case 104: return "Mid-Side"
        case 105: return "X-Y"
        case 106: return "Binaural"
        case 107: return isSimple ? "Ambisonic B Format" : "Ambisonic B Format " + list
        case 108: return "Quadraphonic"
        case 109: return "Pentagonal"
        case 110: return "Hexagonal"
        case 111: return "Octagonal"
        case 112: return "Cube"
        case 130: return isSimple ? "SMPTE DTV" : "SMPTE DTV " + list
        default:
            let low = labels.filter(ChannelLabel.isLowFrequency).count
            return "\(labels.count - low).\(low)" + (isSimple ? "" : " " + list)
        }
    }

    /// The usual layout for a number of channels in a codec's order.
    public static func usual(channels: Int) -> ChannelLayout {
        let tags: [UInt32] = [0, 100, 101, 114, 116, 120, 124, 142, 127]
        return ChannelLayout(tag: (channels > 0 && channels < tags.count ? tags[channels] : discreteInOrder) << 16 | UInt32(channels))
    }
    public static func isKnown(_ tag: UInt32) -> Bool { tag >> 16 != unknown }
}
