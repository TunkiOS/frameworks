// What TXNVersionInformation reports: the text engine's version, in the four
// bytes of a NumVersion, and the features it has by default.

/// The version and features of the Multilingual Text Engine that this library stands in for.
public struct TextEngineVersion: Hashable, Sendable {

    /// The major version, in binary-coded decimal.
    public var major: UInt8
    /// The minor version in the high four bits and the bug-fix version in the low four.
    public var minorAndBugFix: UInt8
    /// The release stage: 0x80 for a final release.
    public var stage: UInt8
    /// The number of a release that isn't final, and 0 for one that is.
    public var nonRelease: UInt8

    /// A version from its parts; the minor and bug-fix versions are each kept to one digit.
    public init(major: UInt8, minor: UInt8, bugFix: UInt8 = 0, stage: UInt8 = 0x80, nonRelease: UInt8 = 0) {
        self.major = major
        self.minorAndBugFix = (minor & 0x0F) << 4 | (bugFix & 0x0F)
        self.stage = stage
        self.nonRelease = nonRelease
    }

    /// The four bytes as one value, major version first: TXNVersionValue.
    public var value: UInt32 {
        UInt32(major) << 24 | UInt32(minorAndBugFix) << 16 | UInt32(stage) << 8 | UInt32(nonRelease)
    }

    /// kTXNWillDefaultToATSUIMask: text is kept as Unicode and measured by the Unicode layout, by default.
    public static let unicodeByDefault: UInt32 = 1 << 0
    /// kTXNWillDefaultToCarbonEventMask: input comes through Carbon events, and Apple events aren't handled.
    public static let carbonEventsByDefault: UInt32 = 1 << 1

    /// The version reported here: 1.3, a final release, the latest one the interface names calls for.
    public static let current = TextEngineVersion(major: 1, minor: 3)
    /// The features reported here: both, as on every Mac OS X from 10.1.
    public static let features = unicodeByDefault | carbonEventsByDefault
}
