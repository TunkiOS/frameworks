import Foundation
import CoreGraphics

// A view controller in an archive. The keys, which values are written and
// when, and which are read, were recorded from the system's UIKit on Mac
// Catalyst 27.0: archiving controllers with NSKeyedArchiver, decoding them
// from a coder that logs what it is asked for, and reading storyboards
// compiled by ibtool. Tests/ContainerArchivingTests.swift pins them.

/// The keys of a view controller's archive.
enum ControllerArchiveKey {
    static let view = "UIView"
    static let title = "UITitle"
    static let tabBarItem = "UITabBarItem"
    static let navigationItem = "UINavigationItem"
    static let parent = "UIParentViewController"
    static let nibName = "UINibName"
    static let viewObjects = "UIExternalObjectsTableForViewLoading"
    static let autoresizesView = "UIAutoresizesArchivedViewToFullSize"
    static let toolbarItems = "UIToolbarItems"
    static let children = "UIChildViewControllers"
    static let definesContext = "UIDefinesPresentationContext"
    static let providesContextStyle = "UIProvidesPresentationContextTransitionStyle"
    static let transitionStyle = "UIModalTransitionStyle"
    static let presentationStyle = "UIModalPresentationStyle"
    static let hidesBottomBar = "UIHidesBottomBarWhenPushed"
    static let popoverSize = "UIContentSizeForViewInPopover"
    static let preferredSize = "UIPreferredContentSize"
    static let restoration = "UIRestorationIdentifier"
    static let keyCommands = "UIAddedKeyCommands"
    static let extendedEdges = "UIKeyEdgesForExtendedLayout"
    static let includesOpaqueBars = "UIKeyExtendedLayoutIncludesOpaqueBars"
    static let adjustsInsets = "UIKeyAutomaticallyAdjustsScrollViewInsets"
}

extension UIViewController {
    /// Reads the controller's values from an archive; what is missing keeps its default.
    @nonobjc func decodeController(from coder: NSCoder) {
        typealias Key = ControllerArchiveKey
        if let view = coder.decodeObject(forKey: Key.view) as? UIView { self.view = view }
        if let title = coder.decodeObject(forKey: Key.title) as? String { state.title = title }
        if let item = coder.decodeObject(forKey: Key.tabBarItem) as? UITabBarItem { barItems.tabBarItem = item }
        if let item = coder.decodeObject(forKey: Key.navigationItem) as? UINavigationItem { barItems.navigationItem = item }
        // QUIRK: a controller's parent is the one its own archive names, and the children listed in a
        // parent's archive do not get it from there; observed by decoding controllers on Mac Catalyst 27.0,
        // pinned by runContainerArchivingTests.
        if let parent = coder.decodeObject(forKey: Key.parent) as? UIViewController, parent !== self { state.parent = parent }
        state.nibName = coder.decodeObject(forKey: Key.nibName) as? String
        if let objects = coder.decodeObject(forKey: Key.viewObjects) as? [String: AnyObject], !objects.isEmpty {
            StoryboardLinks.of(self).viewObjects = objects
        }
        if let items = coder.decodeObject(forKey: Key.toolbarItems) as? [UIBarButtonItem] { barItems.toolbarItems = items }
        if let children = coder.decodeObject(forKey: Key.children) as? [UIViewController] {
            for child in children where child !== self && !state.children.contains(where: { $0 === child }) {
                state.children.append(child)
            }
        }
        if coder.containsValue(forKey: Key.definesContext) { presentationRecord.definesContext = coder.decodeBool(forKey: Key.definesContext) }
        presentationRecord.providesContextStyle = coder.decodeBool(forKey: Key.providesContextStyle)
        if coder.containsValue(forKey: Key.transitionStyle),
           let style = UIModalTransitionStyle(rawValue: coder.decodeInteger(forKey: Key.transitionStyle)) {
            presentationRecord.transitionStyle = style
        }
        if coder.containsValue(forKey: Key.presentationStyle),
           let style = UIModalPresentationStyle(rawValue: coder.decodeInteger(forKey: Key.presentationStyle)) {
            state.style = style
        }
        barItems.hidesBottomBar = coder.decodeBool(forKey: Key.hidesBottomBar)
        if coder.containsValue(forKey: Key.preferredSize),
           let text = coder.decodeObject(forKey: Key.preferredSize) as? String {
            presentationRecord.preferredContentSize = __CGSizeFromString(text)
        }
        preferenceRecord.restorationIdentifier = coder.decodeObject(forKey: Key.restoration) as? String
        for case let command as UIKeyCommand in coder.decodeObject(forKey: Key.keyCommands) as? [Any] ?? [] {
            addKeyCommand(command)
        }
        if coder.containsValue(forKey: Key.extendedEdges) {
            preferenceRecord.extendedEdges = UIRectEdge(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: Key.extendedEdges)))
        }
        if coder.containsValue(forKey: Key.includesOpaqueBars) {
            preferenceRecord.includesOpaqueBars = coder.decodeInteger(forKey: Key.includesOpaqueBars) != 0
        }
        // QUIRK: the scroll view inset flag is written only when it is set, and a missing key reads as
        // set, so a cleared flag does not survive an archive; observed by archiving and decoding controllers
        // on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
        if coder.containsValue(forKey: Key.adjustsInsets) {
            preferenceRecord.adjustsScrollViewInsets = coder.decodeInteger(forKey: Key.adjustsInsets) != 0
        }
    }
}

@objc(UIViewControllerArchiving) @implementation
extension UIViewController {
    /// Writes the controller's values; a value at its default is left out, as the system leaves it out.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        typealias Key = ControllerArchiveKey
        if let view = state.view { coder.encode(view, forKey: Key.view) }
        if let title = state.title { coder.encode(title, forKey: Key.title) }
        let bars = barItems
        if let item = bars.tabBarItem { coder.encode(item, forKey: Key.tabBarItem) }
        if let item = bars.navigationItem { coder.encode(item, forKey: Key.navigationItem) }
        if let name = state.nibName { coder.encode(name, forKey: Key.nibName) }
        if let parent = state.parent { coder.encodeConditionalObject(parent, forKey: Key.parent) }
        // QUIRK: the flag is written, and always cleared; observed by archiving controllers on Mac
        // Catalyst 27.0, pinned by runContainerArchivingTests.
        coder.encode(false, forKey: Key.autoresizesView)
        if let items = bars.toolbarItems { coder.encode(items, forKey: Key.toolbarItems) }
        if !state.children.isEmpty { coder.encode(state.children, forKey: Key.children) }
        if presentationRecord.definesContext != presentationRecord.definesContextByDefault {
            coder.encode(presentationRecord.definesContext, forKey: Key.definesContext)
        }
        if presentationRecord.providesContextStyle { coder.encode(true, forKey: Key.providesContextStyle) }
        if presentationRecord.transitionStyle != .coverVertical {
            coder.encode(presentationRecord.transitionStyle.rawValue, forKey: Key.transitionStyle)
        }
        if state.style != .automatic { coder.encode(state.style.rawValue, forKey: Key.presentationStyle) }
        if bars.hidesBottomBar { coder.encode(true, forKey: Key.hidesBottomBar) }
        coder.encode(__NSStringFromCGSize(archivedPopoverSize), forKey: Key.popoverSize)
        let preferred = presentationRecord.preferredContentSize
        if preferred != .zero { coder.encode(__NSStringFromCGSize(preferred), forKey: Key.preferredSize) }
        if let identifier = preferenceRecord.restorationIdentifier { coder.encode(identifier, forKey: Key.restoration) }
        // The command a navigation controller has by itself is not one that was added.
        let back = (self as? UINavigationController)?.nav.backCommand
        if let commands = keyCommands?.filter({ $0 !== back }), !commands.isEmpty { coder.encode(commands, forKey: Key.keyCommands) }
        if preferenceRecord.extendedEdges != .all {
            coder.encode(Int(preferenceRecord.extendedEdges.rawValue), forKey: Key.extendedEdges)
        }
        if preferenceRecord.includesOpaqueBars { coder.encode(1, forKey: Key.includesOpaqueBars) }
        if preferenceRecord.adjustsScrollViewInsets { coder.encode(1, forKey: Key.adjustsInsets) }
    }
}

extension UIViewController {
    /// The old popover size, kept beside the rest and reached by its Objective-C name.
    @nonobjc var archivedPopoverSize: CGSize {
        var size = CGSize.zero
        if let boxed = value(forKey: "contentSizeForViewInPopover") as? NSValue {
            boxed.getValue(&size, size: MemoryLayout<CGSize>.size)
        }
        return size
    }
}
