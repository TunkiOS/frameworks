#if os(macOS)
import Foundation
import AppKitPrivate

// Starting an application, and the functions that count its windows.

/// Makes the shared application, for a program that runs its own event loop; returns YES.
@c @implementation
public func NSApplicationLoad() -> Bool {
    _ = NSApplication.shared
    return true
}

/// Makes the shared application of the Info.plist's principal class (NSApplication when it names none),
/// loads the main nib and the main storyboard with the application as File's Owner, and runs the application.
@c @implementation
public func NSApplicationMain(_ argc: Int32, _ argv: UnsafeMutablePointer<UnsafePointer<CChar>>?) -> Int32 {
    autoreleasepool {
        let bundle = Bundle.main
        let principal = bundle.object(forInfoDictionaryKey: "NSPrincipalClass") as? String ?? "NSApplication"
        guard let cls = NSClassFromString(principal) ?? NSClassFromString("NSApplication") else {
            fatalError("Unable to find class: \(principal), exiting")
        }
        guard let application = (cls as AnyObject).perform(NSSelectorFromString("sharedApplication"))?.takeUnretainedValue() else {
            fatalError("\(principal) made no shared application")
        }
        if let name = bundle.object(forInfoDictionaryKey: "NSMainNibFile") as? String, !name.isEmpty {
            if let nib = NSNib(nibNamed: name, bundle: bundle) {
                _ = nib.instantiate(withOwner: application, topLevelObjects: nil)
            } else {
                NSLog("Unable to load nib file: %@", name)
            }
        }
        if let name = bundle.object(forInfoDictionaryKey: "NSMainStoryboardFile") as? String, !name.isEmpty {
            loadMainStoryboard(name, bundle: bundle, owner: application)
        }
        (application as? NSApplication)?.run()
    }
    return 0
}

/// Loads the main storyboard: it becomes the main one, its menu is loaded, and its initial controller is shown and kept.
private func loadMainStoryboard(_ name: String, bundle: Bundle, owner: AnyObject) {
    let resources = bundle.resourcePath ?? bundle.bundlePath
    // A missing storyboard would raise; look before asking for it.
    let found = NibFiles.directories(resources: resources).contains { StoryboardInfo(directory: $0 + "/" + name + ".storyboardc") != nil }
    guard found else {
        NSLog("Unable to find the main storyboard: %@", name)
        return
    }
    let storyboard = NSStoryboard.storyboard(name: name, bundle: bundle)
    StoryboardSegueTemplate.mainStoryboard = storyboard
    storyboard.loadMainMenu(owner: owner)
    guard let controller = storyboard.initialController else { return }
    NibLoader.kept.append(controller)
    switch controller {
    case let windowController as NSWindowController: windowController.showWindow(nil)
    case let viewController as NSViewController: StoryboardSegueTemplate.present(viewController)
    default: break
    }
}

/// Sounds the alert; there is no sound here, so it does nothing.
@c @implementation
public func NSBeep() {}

/// The application's windows on screen, front to back.
private func visibleWindowsFrontToBack() -> [NSWindow] {
    NSApplication.shared.orderedWindows.filter(\.isVisible)
}

/// Stores how many of the application's windows are on screen.
@c @implementation
public func NSCountWindows(_ count: UnsafeMutablePointer<Int>) {
    count.pointee = visibleWindowsFrontToBack().count
}

/// Stores the numbers of the application's windows on screen, front to back, at most size of them.
@c @implementation
public func NSWindowList(_ size: Int, _ list: UnsafeMutablePointer<Int>?) {
    guard let list else { return }
    for (index, window) in visibleWindowsFrontToBack().prefix(max(size, 0)).enumerated() {
        list[index] = window.windowNumber
    }
}
#endif
