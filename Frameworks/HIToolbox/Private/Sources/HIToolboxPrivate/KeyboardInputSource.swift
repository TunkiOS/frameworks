import GraphiteEvents

/// The keyboard source available through the portable Graphite keyboard
/// layout. The layout data is a native-endian UCKeyboardLayout resource.
public struct KeyboardInputSource: Sendable {
    public let identifier: String
    public let localizedName: String
    public let languages: [String]
    public let unicodeLayout: [UInt8]

    public static let us = KeyboardInputSource(
        identifier: "com.apple.keylayout.US",
        localizedName: KeyboardLayout.us.name,
        languages: ["en"],
        unicodeLayout: KeyboardLayout.us.unicodeLayoutBytes
    )
}
