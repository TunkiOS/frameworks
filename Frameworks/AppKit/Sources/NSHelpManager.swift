#if os(macOS)
import Foundation

nonisolated(unsafe) private var sharedHelp: NSHelpManager?
nonisolated(unsafe) private var helpModeActive = false

@objc @implementation
extension NSHelpManager {
    /// Help by object, held without holding the object.
    @nonobjc private var contextHelp = NSMapTable<AnyObject, NSAttributedString>.weakToStrongObjects()

    /// The application's help manager, made on first use.
    @objc(sharedHelpManager) class var shared: NSHelpManager {
        if let sharedHelp { return sharedHelp }
        let made = NSHelpManager()
        sharedHelp = made
        return made
    }

    /// Whether a click shows context help.
    @objc(contextHelpModeActive) class var isContextHelpModeActive: Bool {
        @objc(isContextHelpModeActive) get { helpModeActive }
        @objc(setContextHelpModeActive:) set { helpModeActive = newValue }
    }

    /// Sets the help of the object.
    @objc(setContextHelp:forObject:) func setContextHelp(_ attrString: NSAttributedString, for object: Any) {
        contextHelp.setObject(attrString, forKey: object as AnyObject)
    }

    /// Removes the help of the object.
    @objc(removeContextHelpForObject:) func removeContextHelp(for object: Any) { contextHelp.removeObject(forKey: object as AnyObject) }

    /// The help of the object.
    @objc(contextHelpForObject:) func contextHelp(for object: Any) -> NSAttributedString? { contextHelp.object(forKey: object as AnyObject) }

    /// Nothing is shown; whether the object has help.
    @objc(showContextHelpForObject:locationHint:) func showContextHelp(for object: Any, locationHint pt: NSPoint) -> Bool {
        contextHelp(for: object) != nil
    }

    /// There is no help viewer to open.
    @objc(openHelpAnchor:inBook:) func openHelpAnchor(_ anchor: NSHelpManager.AnchorName, inBook book: NSHelpManager.BookName?) {}

    /// There is no help viewer to search.
    @objc(findString:inBook:) func find(_ query: String, inBook book: NSHelpManager.BookName?) {}

    /// There is nowhere to register books.
    @objc(registerBooksInBundle:) func registerBooks(in bundle: Bundle) -> Bool { false }
}
#endif
