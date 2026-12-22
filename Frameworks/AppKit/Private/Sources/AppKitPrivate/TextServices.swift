import Foundation

/// The system services the text classes would reach: Writing Tools and the
/// downloading of fonts. AppKit asks the installed providers; the platform
/// installs real ones, and without them nothing is available.
public enum TextServices {
    /// Whether a Writing Tools service is present.
    nonisolated(unsafe) public static var writingTools: any WritingToolsProvider = AbsentWritingTools()
    /// Where fonts that are not installed come from.
    nonisolated(unsafe) public static var fontAssets: any FontAssetProvider = AbsentFontAssets()
}

/// A Writing Tools service.
public protocol WritingToolsProvider: AnyObject {
    /// Whether Writing Tools can be used now.
    var isAvailable: Bool { get }
}

/// No Writing Tools service: never available.
public final class AbsentWritingTools: WritingToolsProvider {
    /// Makes the provider.
    public init() {}
    /// Never.
    public var isAvailable: Bool { false }
}

/// A source of fonts to download.
public protocol FontAssetProvider: AnyObject {
    /// Fetches the fonts with the PostScript names; returns the names it could install.
    func download(postScriptNames: [String]) -> [String]
}

/// No font source: nothing can be downloaded.
public final class AbsentFontAssets: FontAssetProvider {
    /// Makes the provider.
    public init() {}
    /// Installs nothing.
    public func download(postScriptNames: [String]) -> [String] { [] }
}
