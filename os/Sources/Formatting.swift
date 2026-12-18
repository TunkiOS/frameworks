// The options an OSLogMessage interpolation takes: who may read a value,
// how a number or string is laid out, and the decoders a value is tagged
// with. The declarations are the module's binary interface; what they
// produce is written out by Message.swift.

// MARK: Privacy

@frozen public struct OSLogPrivacy {
    @usableFromInline
    internal enum PrivacyOption {
        case `private`
        case `public`
        case sensitive
        case auto
    }

    /// A redaction applied in place of the value: its hash, or a kind of
    /// Mail data.
    public enum Mask {
        case hash
        case none
        case _mailName
        case _mailAddress
        case _mailSubject
        case _mailSummary
        case _mailAccount
        case _mailbox
        case _mailboxPath
        case _mailAttachmentFileName
    }

    public enum _MailMask {
        case name
        case address
        case subject
        case summary
        case account
        case mailbox
        case mailboxPath
        case attachmentFileName
    }

    @usableFromInline
    internal var privacy: PrivacyOption

    @usableFromInline
    internal var mask: Mask

    @usableFromInline
    internal init(privacy: PrivacyOption, mask: Mask) {
        self.privacy = privacy
        self.mask = mask
    }

    public static var `public`: OSLogPrivacy { Self(privacy: .public, mask: .none) }
    public static var `private`: OSLogPrivacy { .private(mask: .none) }
    public static func `private`(mask: Mask) -> OSLogPrivacy { Self(privacy: .private, mask: mask) }
    public static var sensitive: OSLogPrivacy { .sensitive(mask: .none) }
    public static func sensitive(mask: Mask) -> OSLogPrivacy { Self(privacy: .sensitive, mask: mask) }
    public static var auto: OSLogPrivacy { .auto(mask: .none) }
    public static func auto(mask: Mask) -> OSLogPrivacy { Self(privacy: .auto, mask: mask) }

    /// Private, redacted as the given kind of Mail data.
    public static func mail(_ kind: _MailMask) -> OSLogPrivacy {
        .private(mask: mailMasks[kind] ?? .hash)
    }

    private static let mailMasks: [_MailMask: Mask] = [
        .name: ._mailName, .address: ._mailAddress, .subject: ._mailSubject, .summary: ._mailSummary,
        .account: ._mailAccount, .mailbox: ._mailbox, .mailboxPath: ._mailboxPath,
        .attachmentFileName: ._mailAttachmentFileName,
    ]

    /// The privacy bits of an argument's descriptor.
    @usableFromInline
    internal var argumentFlag: UInt8 { privacy.level.bits }

    /// Whether the value is redacted unless the reader may see private data.
    @usableFromInline
    internal var isAtleastPrivate: Bool { privacy.level.redacted }

    /// Whether a specifier must spell the privacy out: it isn't automatic,
    /// or the value is hashed.
    @usableFromInline
    internal var needsPrivacySpecifier: Bool { privacy != .auto || mask == .hash }

    @usableFromInline
    internal var hasMask: Bool { mask != .none }

    /// The mask argument's payload: the mask's name, up to eight bytes of
    /// it, the first in the lowest byte.
    @usableFromInline
    internal var maskValue: UInt64 {
        maskSpecifier.utf8.prefix(8).reversed().reduce(0) { packed, byte in packed << 8 | UInt64(byte) }
    }

    /// The privacy attributes of a specifier: the privacy's keyword and a
    /// "mask.<name>" for a mask, comma separated; nil when there are none.
    @usableFromInline
    internal var privacySpecifier: String? {
        let words = [privacy.level.keyword, hasMask ? "mask." + maskSpecifier : nil].compactMap { $0 }
        return words.isEmpty ? nil : words.joined(separator: ",")
    }

    /// The name os_log knows the mask by.
    @usableFromInline
    internal var maskSpecifier: String { OSLogPrivacy.maskNames[mask] ?? "hash" }

    private static let maskNames: [Mask: String] = [
        ._mailName: "mailname", ._mailAddress: "mailaddr", ._mailSubject: "mailsubj", ._mailSummary: "mailsumm",
        ._mailAccount: "mailacco", ._mailbox: "mailbox", ._mailboxPath: "mailmbup", ._mailAttachmentFileName: "mailatta",
    ]
}

extension OSLogPrivacy.PrivacyOption: Equatable, Hashable {
    /// How the log treats a value of this privacy.
    fileprivate var level: (bits: UInt8, redacted: Bool, keyword: String?) {
        switch self {
        case .auto: return (0, false, nil)
        case .private: return (1, true, "private")
        case .public: return (2, false, "public")
        case .sensitive: return (5, true, "sensitive")
        }
    }
}

extension OSLogPrivacy.Mask: Equatable, Hashable {}
extension OSLogPrivacy._MailMask: Equatable, Hashable {}

// MARK: Floating-point numbers

@frozen public struct OSLogFloatFormatting {
    @usableFromInline
    internal var explicitPositiveSign: Bool

    @usableFromInline
    internal var uppercase: Bool

    @usableFromInline
    internal var precision: (() -> Int)?

    @usableFromInline
    internal enum Notation {
        case hex
        case fixed
        case exponential
        case hybrid
    }

    @usableFromInline
    internal var notation: Notation

    @usableFromInline
    internal init(explicitPositiveSign: Bool = false, uppercase: Bool = false, precision: (() -> Int)?, notation: Notation) {
        self.notation = notation
        self.precision = precision
        self.uppercase = uppercase
        self.explicitPositiveSign = explicitPositiveSign
    }

    public static var fixed: OSLogFloatFormatting { .fixed() }
    public static var hex: OSLogFloatFormatting { .hex() }
    public static var exponential: OSLogFloatFormatting { .exponential() }
    public static var hybrid: OSLogFloatFormatting { .hybrid() }

    public static func fixed(precision: @autoclosure @escaping () -> Int, explicitPositiveSign: Bool = false,
                             uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: precision, notation: .fixed)
    }

    public static func fixed(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .fixed)
    }

    public static func hex(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .hex)
    }

    public static func exponential(precision: @autoclosure @escaping () -> Int, explicitPositiveSign: Bool = false,
                                   uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: precision, notation: .exponential)
    }

    public static func exponential(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .exponential)
    }

    public static func hybrid(precision: @autoclosure @escaping () -> Int, explicitPositiveSign: Bool = false,
                              uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: precision, notation: .hybrid)
    }

    public static func hybrid(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .hybrid)
    }
}

extension OSLogFloatFormatting.Notation: Equatable, Hashable {}

// MARK: Integers

@frozen public struct OSLogIntegerFormatting {
    @usableFromInline
    internal var radix: Int

    @usableFromInline
    internal var explicitPositiveSign: Bool

    @usableFromInline
    internal var includePrefix: Bool

    @usableFromInline
    internal var uppercase: Bool

    @usableFromInline
    internal var minDigits: (() -> Int)?

    @usableFromInline
    internal init(radix: Int = 10, explicitPositiveSign: Bool = false, includePrefix: Bool = false,
                  uppercase: Bool = false, minDigits: (() -> Int)?) {
        (self.radix, self.explicitPositiveSign, self.includePrefix, self.uppercase, self.minDigits) =
            (radix, explicitPositiveSign, includePrefix, uppercase, minDigits)
    }

    public static var decimal: OSLogIntegerFormatting { .decimal() }
    public static var hex: OSLogIntegerFormatting { .hex() }
    public static var octal: OSLogIntegerFormatting { .octal() }

    public static func decimal(explicitPositiveSign: Bool = false, minDigits: @autoclosure @escaping () -> Int) -> OSLogIntegerFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, minDigits: minDigits)
    }

    public static func decimal(explicitPositiveSign: Bool = false) -> OSLogIntegerFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, minDigits: nil)
    }

    public static func hex(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false,
                           minDigits: @autoclosure @escaping () -> Int) -> OSLogIntegerFormatting {
        Self(radix: 16, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: minDigits)
    }

    public static func hex(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false) -> OSLogIntegerFormatting {
        Self(radix: 16, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: nil)
    }

    public static func octal(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false,
                             minDigits: @autoclosure @escaping () -> Int) -> OSLogIntegerFormatting {
        Self(radix: 8, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: minDigits)
    }

    public static func octal(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false) -> OSLogIntegerFormatting {
        Self(radix: 8, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: nil)
    }
}

// MARK: Alignment

@usableFromInline
internal enum OSLogCollectionBound {
    case start
    case end
}

extension OSLogCollectionBound: Equatable, Hashable {}

@frozen public struct OSLogStringAlignment {
    @usableFromInline
    internal var minimumColumnWidth: (() -> Int)?

    @usableFromInline
    internal var anchor: OSLogCollectionBound

    @usableFromInline
    internal init(minimumColumnWidth: (() -> Int)? = nil, anchor: OSLogCollectionBound = .end) {
        self.anchor = anchor
        self.minimumColumnWidth = minimumColumnWidth
    }

    public static var none: OSLogStringAlignment { Self() }

    /// Padded on the left to the width.
    public static func right(columns: @autoclosure @escaping () -> Int) -> OSLogStringAlignment {
        Self(minimumColumnWidth: columns)
    }

    /// Padded on the right to the width.
    public static func left(columns: @autoclosure @escaping () -> Int) -> OSLogStringAlignment {
        Self(minimumColumnWidth: columns, anchor: .start)
    }
}

// MARK: Decoders

public enum OSLogPointerFormat {
    case ipv6Address
    case timeval
    case timespec
    case uuid
    case sockaddr
    case none
}

extension OSLogPointerFormat: Equatable, Hashable {}

public enum OSLogBoolFormat {
    case truth
    case answer
}

extension OSLogBoolFormat: Equatable, Hashable {}

public enum OSLogInt32ExtendedFormat {
    case ipv4Address
    case secondsSince1970
    case darwinErrno
    case darwinMode
    case darwinSignal
    case machErrno
    case bitrate
    case bitrateIEC
    case byteCount
    case byteCountIEC
    case truth
    case answer

    /// The decoder os_log shows the value with.
    internal var tag: String { OSLogInt32ExtendedFormat.decoders[self]! }

    private static let decoders: [OSLogInt32ExtendedFormat: String] = [
        .ipv4Address: "network:in_addr", .secondsSince1970: "time_t",
        .darwinErrno: "darwin.errno", .darwinMode: "darwin.mode", .darwinSignal: "darwin.signal", .machErrno: "mach.errno",
        .bitrate: "bitrate", .bitrateIEC: "iec-bitrate", .byteCount: "bytes", .byteCountIEC: "iec-bytes",
        .truth: "bool", .answer: "BOOL",
    ]
}

extension OSLogInt32ExtendedFormat: Equatable, Hashable {}

public enum OSLogIntExtendedFormat {
    case bitrate
    case bitrateIEC
    case byteCount
    case byteCountIEC
    case secondsSince1970

    /// The decoder os_log shows the value with. Compiled into its callers,
    /// so it names nothing private.
    @_alwaysEmitIntoClient
    internal var tag: String {
        if self == .secondsSince1970 { return "time_t" }
        let iec = self == .bitrateIEC || self == .byteCountIEC
        let unit = self == .bitrate || self == .bitrateIEC ? "bitrate" : "bytes"
        return iec ? "iec-" + unit : unit
    }
}

extension OSLogIntExtendedFormat: Equatable, Hashable {}

/// What a metric's value does, which the metric types' inlined methods
/// pass on.
@usableFromInline
internal enum OSMetricOperation {
    case add
    case subtract
    case set
    case reset
}

extension OSMetricOperation: Equatable, Hashable {}
