#if os(macOS)
import Foundation

/// Whether the UTF-16 unit is part of a word: a letter or a digit.
private func isWordUnit(_ unit: unichar) -> Bool {
    guard let scalar = Unicode.Scalar(unit) else { return true }
    return CharacterSet.alphanumerics.contains(scalar)
}

@objc(NSApplicationAdditions) @implementation
extension NSApplication {
    /// QUIRK: yes, as the system answers with nothing on screen that shows high dynamic range
    /// (observed on macOS 27.0.1); pinned by ApplicationPlaceholderTests.
    @objc var applicationShouldSuppressHighDynamicRangeContent: Bool { true }

    @objc(yieldActivationToApplicationWithBundleIdentifier:) func yieldActivation(toApplicationWithBundleIdentifier bundleIdentifier: String) {}

    @objc(detachDrawingThread:toTarget:withObject:) class func detachDrawingThread(_ selector: Selector, toTarget target: Any, with argument: Any?) {
        Thread.detachNewThreadSelector(selector, toTarget: target, with: argument)
    }

    @objc(orderFrontCharacterPalette:) func orderFrontCharacterPalette(_ sender: Any?) {}

    @objc(removeWindowsItem:) func removeWindowsItem(_ win: NSWindow) {
        guard let menu = windowsMenu else { return }
        for item in menu.items where item.target as AnyObject? === win { menu.removeItem(item) }
    }

    /// The new item makes the window key and brings it to the front when chosen.
    @objc(addWindowsItem:title:filename:) func addWindowsItem(_ win: NSWindow, title string: String, filename isFilename: Bool) {
        guard let menu = windowsMenu, !win.isExcludedFromWindowsMenu,
              !menu.items.contains(where: { $0.target as AnyObject? === win }) else { return }
        let title = isFilename ? (string as NSString).lastPathComponent : string
        let item = NSMenuItem(title: title, action: #selector(NSWindow.makeKeyAndOrderFront(_:)), keyEquivalent: "")
        item.target = win
        menu.addItem(item)
    }

    @objc(updateWindowsItem:) func updateWindowsItem(_ win: NSWindow) {}

    @objc func disableRelaunchOnLogin() {}

    @objc func enableRelaunchOnLogin() {}

    @objc(activateContextHelpMode:) func activateContextHelpMode(_ sender: Any?) {
        NSHelpManager.isContextHelpModeActive = true
    }

    @objc(showHelp:) func showHelp(_ sender: Any?) {}

    @objc(toggleTouchBarCustomizationPalette:) func toggleTouchBarCustomizationPalette(_ sender: Any?) {}

    @objc(runPageLayout:) func runPageLayout(_ sender: Any?) {
        _ = NSPageLayout().runModal()
    }

    /// QUIRK: a word starts after any character that is not a letter or a digit, judged in the
    /// whole string even where the range starts inside a word; case is ignored but accents are
    /// not; the found range covers the word the match starts in, cut at the end of the range; on
    /// failure it is {NSNotFound, 0}. Observed on macOS 27.0.1; pinned by ApplicationPlaceholderTests.
    @objc(searchString:inUserInterfaceItemString:searchRange:foundRange:)
    func searchString(_ searchString: String, inUserInterfaceItemString stringToSearch: String, range searchRange: NSRange, found foundRange: UnsafeMutablePointer<NSRange>?) -> Bool {
        let text = stringToSearch as NSString
        let needle = searchString as NSString
        let end = min(NSMaxRange(searchRange), text.length)
        foundRange?.pointee = NSRange(location: NSNotFound, length: 0)
        guard needle.length > 0, searchRange.location <= end else { return false }
        var start = searchRange.location
        while start + needle.length <= end {
            let atWordStart = isWordUnit(text.character(at: start)) && (start == 0 || !isWordUnit(text.character(at: start - 1)))
            if atWordStart, text.compare(searchString, options: .caseInsensitive, range: NSRange(location: start, length: needle.length)) == .orderedSame {
                var wordEnd = start
                while wordEnd < end, isWordUnit(text.character(at: wordEnd)) { wordEnd += 1 }
                foundRange?.pointee = NSRange(location: start, length: wordEnd - start)
                return true
            }
            start += 1
        }
        return false
    }

    /// No window state is saved here, so there is never a window to restore and the handler is not called.
    @objc(restoreWindowWithIdentifier:state:completionHandler:)
    func restoreWindow(withIdentifier identifier: NSUserInterfaceItemIdentifier, state: NSCoder, completionHandler: @escaping (NSWindow?, Error?) -> Void) -> Bool {
        false
    }

    @objc func extendStateRestoration() {}

    @objc func completeStateRestoration() {}
}
#endif
