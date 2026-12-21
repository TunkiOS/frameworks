#if os(macOS)
import Foundation
import ObjectiveC
import AppKitPrivate

@objc @implementation
extension NSTitlebarAccessoryViewController {
    private var attribute: NSLayoutConstraint.Attribute = .bottom
    private var minimumFullScreenHeight: CGFloat = 0
    private var accessoryHidden = false
    private var adjustsSize = true
    private var edgeEffectStyle: AnyObject?

    /// Where the view goes in the title bar.
    @objc var layoutAttribute: NSLayoutConstraint.Attribute {
        get { attribute }
        set { attribute = newValue }
    }
    /// The least height in full screen.
    @objc var fullScreenMinHeight: CGFloat {
        get { minimumFullScreenHeight }
        set { minimumFullScreenHeight = newValue }
    }
    /// Whether the view is hidden.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { accessoryHidden }
        set {
            accessoryHidden = newValue
            viewIfLoaded?.isHidden = newValue
        }
    }
    /// Whether the window sizes the view to fit.
    @objc var automaticallyAdjustsSize: Bool {
        get { adjustsSize }
        set { adjustsSize = newValue }
    }

    /// QUIRK: the automatic style until set (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @available(macOS 26.1, *)
    @objc var preferredScrollEdgeEffectStyle: NSScrollEdgeEffectStyle {
        get { (edgeEffectStyle as? NSScrollEdgeEffectStyle) ?? .automatic }
        set { edgeEffectStyle = newValue }
    }

    /// Called before the view goes on screen.
    @objc public override func viewWillAppear() { super.viewWillAppear() }
    /// Called after the view went on screen.
    @objc public override func viewDidAppear() { super.viewDidAppear() }
    /// Called after the view left the screen.
    @objc public override func viewDidDisappear() { super.viewDidDisappear() }
}

private nonisolated(unsafe) var accessoriesKey: UInt8 = 0

@objc(NSTitlebarAccessories) @implementation
extension NSWindow {
    /// The accessories, in order.
    @objc var titlebarAccessoryViewControllers: [NSTitlebarAccessoryViewController] {
        get { objc_getAssociatedObject(self, &accessoriesKey) as? [NSTitlebarAccessoryViewController] ?? [] }
        set { objc_setAssociatedObject(self, &accessoriesKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }

    /// Puts an accessory last.
    @objc(addTitlebarAccessoryViewController:) func addTitlebarAccessoryViewController(_ childViewController: NSTitlebarAccessoryViewController) {
        insertTitlebarAccessoryViewController(childViewController, at: titlebarAccessoryViewControllers.count)
    }

    /// Puts an accessory at the index; one the window has already stays where it is.
    @objc(insertTitlebarAccessoryViewController:atIndex:)
    func insertTitlebarAccessoryViewController(_ childViewController: NSTitlebarAccessoryViewController, at index: Int) {
        var accessories = titlebarAccessoryViewControllers
        guard !accessories.contains(where: { $0 === childViewController }) else { return }
        accessories.insert(childViewController, at: clampedInsertionIndex(index, count: accessories.count))
        titlebarAccessoryViewControllers = accessories
    }

    /// Takes out the accessory at the index.
    @objc(removeTitlebarAccessoryViewControllerAtIndex:) func removeTitlebarAccessoryViewController(at index: Int) {
        var accessories = titlebarAccessoryViewControllers
        guard accessories.indices.contains(index) else { return }
        accessories.remove(at: index)
        titlebarAccessoryViewControllers = accessories
    }
}
#endif
