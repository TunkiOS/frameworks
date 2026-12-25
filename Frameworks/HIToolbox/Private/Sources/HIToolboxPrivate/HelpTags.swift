// The Help Manager's help tags: what each control, window, menu title and
// menu item was given to say, the procedures that supply it late, and the
// settings for showing tags. Nothing here draws a tag.

/// What one thing that can have a help tag was given.
public struct HelpTag: Equatable, Sendable {
    /// The bytes of the HMHelpContentRec last set, nil until one is.
    public var content: [UInt8]?
    /// The content procedure last installed, an address, 0 for none.
    public var callback: UInt = 0

    public init() {}
}

/// The layout of an HMHelpContentRec: a version (4 bytes), a hot rectangle
/// (8), a side (2), then two contents of a type (4) and 256 bytes of value
/// each. The longest value is a Str255, so the layout is the same whatever
/// a pointer's size.
public enum HelpContentLayout {
    public static let size = 534
    /// kMacHelpVersion.
    public static let version: UInt32 = 3
    /// kHMNoContent, 'none'.
    public static let noContent: UInt32 = 0x6E6F_6E65
    /// kHMCFStringContent 'cfst' and kHMCFStringLocalizedContent 'cfsl'.
    static let stringContents: [UInt32] = [0x6366_7374, 0x6366_736C]

    /// Where the type of the minimum (0) or maximum (1) content starts.
    public static func typeOffset(of index: Int) -> Int { 14 + 260 * index }

    /// A record that says nothing: the current version, an empty hot
    /// rectangle, the default side and no content of either kind.
    public static var empty: [UInt8] {
        var bytes = [UInt8](repeating: 0, count: size)
        write(version, to: &bytes, at: 0)
        write(noContent, to: &bytes, at: typeOffset(of: 0))
        write(noContent, to: &bytes, at: typeOffset(of: 1))
        return bytes
    }

    /// The type of one of a record's contents, 0 for a short record.
    public static func type(of index: Int, in bytes: [UInt8]) -> UInt32 {
        read(UInt32.self, from: bytes, at: typeOffset(of: index)) ?? 0
    }

    /// The Core Foundation strings a record names, as addresses: those of
    /// its string and localized string contents that aren't NULL.
    public static func strings(in bytes: [UInt8]) -> [UInt] {
        (0 ..< 2).compactMap { index in
            guard stringContents.contains(type(of: index, in: bytes)),
                  let address = read(UInt.self, from: bytes, at: typeOffset(of: index) + 4), address != 0
            else { return nil }
            return address
        }
    }

    private static func read<Value: FixedWidthInteger>(_ type: Value.Type, from bytes: [UInt8], at offset: Int) -> Value? {
        guard offset >= 0, offset + MemoryLayout<Value>.size <= bytes.count else { return nil }
        return bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: Value.self) }
    }

    private static func write<Value: FixedWidthInteger>(_ value: Value, to bytes: inout [UInt8], at offset: Int) {
        withUnsafeBytes(of: value) { source in
            for (index, byte) in source.enumerated() { bytes[offset + index] = byte }
        }
    }
}

/// The Help Manager's settings for the program, and the tag HMDisplayTag
/// last put up.
public final class HelpTagSettings {
    nonisolated(unsafe) public static let shared = HelpTagSettings()

    /// HMSetHelpTagsDisplayed's flag: on when a program starts.
    public var areDisplayed = true
    /// HMSetTagDelay's time, milliseconds when positive and microseconds
    /// when negative. 0 until it is set.
    public var delay: Int32 = 0
    /// The record HMDisplayTag was last given, until HMHideTag.
    public private(set) var shown: [UInt8]?

    public init() {}

    public func display(_ content: [UInt8]) { shown = content }

    public func hide() { shown = nil }
}
