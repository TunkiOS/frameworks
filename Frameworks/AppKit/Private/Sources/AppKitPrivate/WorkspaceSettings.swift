import Foundation

/// The display settings of accessibility the user chose, as the platform reports them.
public struct AccessibilityDisplaySettings: Equatable, Sendable {
    /// Raise contrast.
    public var increaseContrast = false
    /// Tell things apart by more than colour.
    public var differentiateWithoutColor = false
    /// Make translucent surfaces opaque.
    public var reduceTransparency = false
    /// Reduce motion.
    public var reduceMotion = false
    /// Show colours inverted.
    public var invertColors = false
    /// VoiceOver is on.
    public var voiceOverEnabled = false
    /// Switch Control is on.
    public var switchControlEnabled = false

    /// Every setting off.
    public init() {}
}

/// Where the desktop pictures of the screens go: the platform's desktop.
/// AppKit keeps them by screen name and tells the sink each change.
public protocol DesktopPictureSink: AnyObject {
    /// The picture of a screen changed.
    func setPicture(_ url: URL, options: [String: Any], forScreen screen: String)
}

/// The workspace's settings: the accessibility display settings and the
/// desktop pictures, kept until the platform installs its own.
public enum WorkspaceSettings {
    nonisolated(unsafe) private static var display = AccessibilityDisplaySettings()
    nonisolated(unsafe) private static var pictures: [String: (url: URL, options: [String: Any])] = [:]
    nonisolated(unsafe) private static var sink: DesktopPictureSink?

    /// The picture every screen shows until another is set.
    public static let defaultDesktopPicture = URL(fileURLWithPath: "/System/Library/CoreServices/DefaultDesktop.heic")

    /// The accessibility display settings; the platform sets them as the user changes them.
    public static var accessibilityDisplay: AccessibilityDisplaySettings {
        get { display }
        set { display = newValue }
    }

    /// The desktop the pictures go to; nil keeps them here only.
    public static var desktopSink: DesktopPictureSink? {
        get { sink }
        set { sink = newValue }
    }

    /// The picture of a screen and how it is drawn.
    public static func desktopPicture(forScreen screen: String) -> (url: URL, options: [String: Any]) {
        pictures[screen] ?? (defaultDesktopPicture, [:])
    }

    /// Sets the picture of a screen.
    public static func setDesktopPicture(_ url: URL, options: [String: Any], forScreen screen: String) {
        pictures[screen] = (url, options)
        sink?.setPicture(url, options: options, forScreen: screen)
    }
}

/// The older workspace file operations, on the files of a folder.
@frozen public enum WorkspaceFileOperation: String, Sendable {
    /// Move the files into the destination.
    case move = "move"
    /// Copy the files into the destination.
    case copy = "copy"
    /// Link the files into the destination.
    case link = "link"
    /// Delete the files for good.
    case destroy = "destroy"
    /// Make a copy of each file beside it.
    case duplicate = "duplicate"
    /// Put the files in the trash.
    case recycle = "recycle"

    /// The name a copy beside the original gets: "name copy.ext", then
    /// "name copy 2.ext" and on, the first that `taken` does not hold.
    public static func duplicateName(of name: String, taken: (String) -> Bool) -> String {
        let ext = (name as NSString).pathExtension
        let base = ext.isEmpty ? name : (name as NSString).deletingPathExtension
        var number = 1
        while true {
            let stem = number == 1 ? "\(base) copy" : "\(base) copy \(number)"
            let candidate = ext.isEmpty ? stem : "\(stem).\(ext)"
            if !taken(candidate) { return candidate }
            number += 1
        }
    }
}

/// The places applications are looked for by name, in order.
public enum ApplicationSearch {
    /// The folders searched, the user's own first.
    public static func folders(home: String = NSHomeDirectory()) -> [String] {
        ["\(home)/Applications", "/Applications", "/Applications/Utilities", "/System/Applications",
         "/System/Applications/Utilities", "/System/Library/CoreServices", "/System/Volumes/Preboot/Cryptexes/App/System/Applications"]
    }

    /// The path of the application of a name ("TextEdit" or "TextEdit.app")
    /// or a path, found with `exists`; nil when there is none.
    public static func path(forApplication name: String, home: String = NSHomeDirectory(), exists: (String) -> Bool) -> String? {
        guard !name.isEmpty else { return nil }
        if name.hasPrefix("/") { return exists(name) ? name : nil }
        let bundle = name.hasSuffix(".app") ? name : name + ".app"
        for folder in folders(home: home) {
            let candidate = folder + "/" + bundle
            if exists(candidate) { return candidate }
        }
        return nil
    }
}
