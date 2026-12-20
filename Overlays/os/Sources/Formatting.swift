// The options an OSLogMessage interpolation takes: who may read a value,
// how a number or string is laid out, and the decoders a value is tagged
// with. The declarations are the module's binary interface; what they
// produce is written out by Message.swift.

// MARK: Privacy

/// Who may read an interpolated value in the log, and what is shown
/// in its place to those who may not.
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
        /// Shows a hash of the value, so equal values can be matched
        /// without being revealed.
        case hash

        /// Shows no mask: the value is either shown or redacted whole.
        case none

        /// A person's name in Mail data.
        case _mailName

        /// An email address in Mail data.
        case _mailAddress

        /// A message subject in Mail data.
        case _mailSubject

        /// A message summary in Mail data.
        case _mailSummary

        /// An account in Mail data.
        case _mailAccount

        /// A mailbox name in Mail data.
        case _mailbox

        /// A mailbox path in Mail data.
        case _mailboxPath

        /// An attachment's file name in Mail data.
        case _mailAttachmentFileName
    }

    /// The kinds of Mail data `mail(_:)` can redact.
    public enum _MailMask {
        /// A person's name.
        case name

        /// An email address.
        case address

        /// A message subject.
        case subject

        /// A message summary.
        case summary

        /// An account.
        case account

        /// A mailbox name.
        case mailbox

        /// A mailbox path.
        case mailboxPath

        /// An attachment's file name.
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

    /// Always shown, even where private data is hidden.
    public static var `public`: OSLogPrivacy { Self(privacy: .public, mask: .none) }

    /// Hidden unless the reader may see private data.
    public static var `private`: OSLogPrivacy { .private(mask: .none) }

    /// Private, with the given mask shown in place of the value.
    public static func `private`(mask: Mask) -> OSLogPrivacy { Self(privacy: .private, mask: mask) }

    /// Hidden like private data, and marked as sensitive so the
    /// system can handle it with more care.
    public static var sensitive: OSLogPrivacy { .sensitive(mask: .none) }

    /// Sensitive, with the given mask shown in place of the value.
    public static func sensitive(mask: Mask) -> OSLogPrivacy { Self(privacy: .sensitive, mask: mask) }

    /// Lets the system decide: scalars are shown, while strings and
    /// objects are treated as private.
    public static var auto: OSLogPrivacy { .auto(mask: .none) }

    /// Automatic privacy, with the given mask for values that end up
    /// hidden.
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

/// How a floating-point value is written: notation, precision, sign
/// and case.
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

    /// Fixed-point notation, as in 3.140000.
    public static var fixed: OSLogFloatFormatting { .fixed() }

    /// Hexadecimal notation, as in 0x1.92p+1.
    public static var hex: OSLogFloatFormatting { .hex() }

    /// Exponential notation, as in 3.140000e+00.
    public static var exponential: OSLogFloatFormatting { .exponential() }

    /// Fixed or exponential notation, whichever is shorter.
    public static var hybrid: OSLogFloatFormatting { .hybrid() }

    /// Fixed-point notation with the given number of fraction digits.
    /// `explicitPositiveSign` adds a + to positive values; `uppercase`
    /// capitalizes letters such as INF.
    public static func fixed(precision: @autoclosure @escaping () -> Int, explicitPositiveSign: Bool = false,
                             uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: precision, notation: .fixed)
    }

    /// Fixed-point notation with the default precision.
    public static func fixed(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .fixed)
    }

    /// Hexadecimal notation.
    public static func hex(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .hex)
    }

    /// Exponential notation with the given number of fraction digits.
    public static func exponential(precision: @autoclosure @escaping () -> Int, explicitPositiveSign: Bool = false,
                                   uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: precision, notation: .exponential)
    }

    /// Exponential notation with the default precision.
    public static func exponential(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .exponential)
    }

    /// Fixed or exponential notation with the given number of
    /// significant digits.
    public static func hybrid(precision: @autoclosure @escaping () -> Int, explicitPositiveSign: Bool = false,
                              uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: precision, notation: .hybrid)
    }

    /// Fixed or exponential notation with the default precision.
    public static func hybrid(explicitPositiveSign: Bool = false, uppercase: Bool = false) -> OSLogFloatFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, uppercase: uppercase, precision: nil, notation: .hybrid)
    }
}

extension OSLogFloatFormatting.Notation: Equatable, Hashable {}

// MARK: Integers

/// How an integer is written: radix, sign, prefix, case and minimum
/// number of digits.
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

    /// Base 10.
    public static var decimal: OSLogIntegerFormatting { .decimal() }

    /// Base 16, in lowercase, without a prefix.
    public static var hex: OSLogIntegerFormatting { .hex() }

    /// Base 8, without a prefix.
    public static var octal: OSLogIntegerFormatting { .octal() }

    /// Base 10, padded with zeros to at least `minDigits` digits.
    /// `explicitPositiveSign` adds a + to positive values.
    public static func decimal(explicitPositiveSign: Bool = false, minDigits: @autoclosure @escaping () -> Int) -> OSLogIntegerFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, minDigits: minDigits)
    }

    /// Base 10. `explicitPositiveSign` adds a + to positive values.
    public static func decimal(explicitPositiveSign: Bool = false) -> OSLogIntegerFormatting {
        Self(explicitPositiveSign: explicitPositiveSign, minDigits: nil)
    }

    /// Base 16, padded with zeros to at least `minDigits` digits.
    /// `includePrefix` adds 0x; `uppercase` writes A-F.
    public static func hex(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false,
                           minDigits: @autoclosure @escaping () -> Int) -> OSLogIntegerFormatting {
        Self(radix: 16, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: minDigits)
    }

    /// Base 16. `includePrefix` adds 0x; `uppercase` writes A-F.
    public static func hex(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false) -> OSLogIntegerFormatting {
        Self(radix: 16, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: nil)
    }

    /// Base 8, padded with zeros to at least `minDigits` digits.
    /// `includePrefix` adds 0o.
    public static func octal(explicitPositiveSign: Bool = false, includePrefix: Bool = false, uppercase: Bool = false,
                             minDigits: @autoclosure @escaping () -> Int) -> OSLogIntegerFormatting {
        Self(radix: 8, explicitPositiveSign: explicitPositiveSign, includePrefix: includePrefix, uppercase: uppercase, minDigits: minDigits)
    }

    /// Base 8. `includePrefix` adds 0o.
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

/// How a value is padded to a minimum width in the message.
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

    /// No padding.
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

/// How the bytes an interpolated pointer refers to are shown.
public enum OSLogPointerFormat {
    /// An IPv6 address (`in6_addr`).
    case ipv6Address

    /// A `timeval` time.
    case timeval

    /// A `timespec` time.
    case timespec

    /// A UUID (`uuid_t`).
    case uuid

    /// A socket address (`sockaddr`).
    case sockaddr

    /// Raw bytes.
    case none
}

extension OSLogPointerFormat: Equatable, Hashable {}

/// How a Bool is shown.
public enum OSLogBoolFormat {
    /// As true or false.
    case truth

    /// As YES or NO.
    case answer
}

extension OSLogBoolFormat: Equatable, Hashable {}

/// How a 32-bit integer is interpreted when it is shown.
public enum OSLogInt32ExtendedFormat {
    /// An IPv4 address in network byte order.
    case ipv4Address

    /// A date, as seconds since 1970.
    case secondsSince1970

    /// An errno value, shown with its name.
    case darwinErrno

    /// A file mode, shown as permission bits.
    case darwinMode

    /// A signal number, shown with its name.
    case darwinSignal

    /// A Mach error code, shown with its name.
    case machErrno

    /// A bit rate, in powers of 1000.
    case bitrate

    /// A bit rate, in powers of 1024.
    case bitrateIEC

    /// A byte count, in powers of 1000.
    case byteCount

    /// A byte count, in powers of 1024.
    case byteCountIEC

    /// Zero or nonzero, as false or true.
    case truth

    /// Zero or nonzero, as NO or YES.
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

/// How a word-sized integer is interpreted when it is shown.
public enum OSLogIntExtendedFormat {
    /// A bit rate, in powers of 1000.
    case bitrate

    /// A bit rate, in powers of 1024.
    case bitrateIEC

    /// A byte count, in powers of 1000.
    case byteCount

    /// A byte count, in powers of 1024.
    case byteCountIEC

    /// A date, as seconds since 1970.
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
