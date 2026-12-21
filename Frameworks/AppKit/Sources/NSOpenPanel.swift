#if os(macOS)
import Foundation

private final class OpenPanelState {
    var resolvesAliases = true
    var allowsMultipleSelection = false
    var canChooseFiles = true
    var canChooseDirectories = false
    var canResolveUbiquitousConflicts = true
    var canDownloadUbiquitousContents = true
    var accessoryViewDisclosed = false
}

@objc @implementation
extension NSOpenPanel {
    @nonobjc private var openPanel = OpenPanelState()

    /// Makes a panel around the content rectangle.
    @objc(initWithContentRect:styleMask:backing:defer:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
    }

    /// Makes a panel around the content rectangle, on the screen.
    @objc(initWithContentRect:styleMask:backing:defer:screen:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool, screen: NSScreen?) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag, screen: screen)
    }

    /// The files chosen in the last run.
    @objc(URLs) var urls: [URL] { chosenURLs }

    /// Whether an alias gives the file it points to.
    @objc var resolvesAliases: Bool {
        get { openPanel.resolvesAliases }
        set { openPanel.resolvesAliases = newValue }
    }

    /// Whether more than one item may be chosen.
    @objc var allowsMultipleSelection: Bool {
        get { openPanel.allowsMultipleSelection }
        set { openPanel.allowsMultipleSelection = newValue }
    }

    /// Whether files may be chosen.
    @objc var canChooseFiles: Bool {
        get { openPanel.canChooseFiles }
        set { openPanel.canChooseFiles = newValue }
    }

    /// Whether folders may be chosen.
    @objc var canChooseDirectories: Bool {
        get { openPanel.canChooseDirectories }
        set { openPanel.canChooseDirectories = newValue }
    }

    /// Whether conflicting cloud versions are resolved.
    @objc var canResolveUbiquitousConflicts: Bool {
        get { openPanel.canResolveUbiquitousConflicts }
        set { openPanel.canResolveUbiquitousConflicts = newValue }
    }

    /// Whether cloud files are downloaded.
    @objc var canDownloadUbiquitousContents: Bool {
        get { openPanel.canDownloadUbiquitousContents }
        set { openPanel.canDownloadUbiquitousContents = newValue }
    }

    /// Whether the accessory view is shown.
    @objc(accessoryViewDisclosed) var isAccessoryViewDisclosed: Bool {
        @objc(isAccessoryViewDisclosed) get { openPanel.accessoryViewDisclosed }
        @objc(setAccessoryViewDisclosed:) set { openPanel.accessoryViewDisclosed = newValue }
    }
}
#endif
