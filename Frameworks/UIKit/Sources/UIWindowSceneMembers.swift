import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC

// A window scene's geometry and the objects that describe its window:
// size restrictions, windowing behaviors, the status bar, the screenshot
// service and system protection. A scene fills the one screen here, in the
// application's interface orientation.

@objc @implementation
extension UIWindowScene.Geometry {
    @nonobjc final var frame = CGRect.zero
    @nonobjc final var orientation = UIInterfaceOrientation.unknown
    @nonobjc final weak var space: (any UICoordinateSpace)?

    @objc override init() { super.init() }

    @nonobjc convenience init(frame: CGRect, orientation: UIInterfaceOrientation, space: (any UICoordinateSpace)?) {
        self.init()
        self.frame = frame
        self.orientation = orientation
        self.space = space
    }

    // The header makes it unavailable only on devices, so a macOS build needs it as well.
    #if targetEnvironment(macCatalyst) || os(macOS)
    @objc var systemFrame: CGRect { frame }
    #endif
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var coordinateSpace: any UICoordinateSpace { space ?? UIScreen.main.coordinateSpace }
    @objc var interfaceOrientation: UIInterfaceOrientation { orientation }
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(interfaceOrientationLocked) var isInterfaceOrientationLocked: Bool {
        @objc(isInterfaceOrientationLocked) get { false }
    }
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(interactivelyResizing) var isInteractivelyResizing: Bool {
        @objc(isInteractivelyResizing) get { false }
    }

    // The system's objects take these two by their keys too, which the header does not say; observed with `setValue(_:forKey:)`
    // on Mac Catalyst 27.0, pinned by runSceneGeometryDescriptionTests.
    @objc(setInterfaceOrientation:) private func take(orientation: UIInterfaceOrientation) { self.orientation = orientation }
    @objc(setCoordinateSpace:) private func take(space: (any UICoordinateSpace)?) { self.space = space }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        UIWindowScene.Geometry(frame: frame, orientation: orientation, space: space)
    }

    /// The bounds the scene's coordinates span, its orientation by name and number, and whether the user is resizing it.
    @objc(_compatDescription) private func compatDescription() -> String {
        // The numbers name where the home button is: 3 is the landscape in which it is at the right.
        let names = ["unknown", "portrait", "portraitUpsideDown", "landscapeRight", "landscapeLeft"], number = orientation.rawValue
        let bounds = space?.bounds ?? .zero
        func plain(_ value: CGFloat) -> String { String(format: "%.17g", Double(value)) }
        return String(format: "<%@: 0x%lx; coordinateSpace.bounds: ", NSStringFromClass(type(of: self)) as NSString, unsafeBitCast(self, to: Int.self))
            + "{{\(plain(bounds.minX)), \(plain(bounds.minY))}, {\(plain(bounds.width)), \(plain(bounds.height))}}; interfaceOrientation: "
            + "\(names.indices.contains(number) ? names[number] : "INVALID") (\(number)); isInteractivelyResizing: NO>"
    }
}

@objc @implementation
extension UIWindowScene.GeometryPreferences {
}

@objc @implementation
extension UIWindowScene.GeometryPreferences.iOS {
    @nonobjc final var orientations: UInt = 0

    @objc override init() { super.init() }

    @objc(initWithInterfaceOrientations:) convenience init(interfaceOrientations: UIInterfaceOrientationMask) {
        self.init()
        orientations = interfaceOrientations.rawValue
    }

    @objc(interfaceOrientations) var __interfaceOrientations: UIInterfaceOrientationMask {
        get { UIInterfaceOrientationMask(rawValue: orientations) }
        set { orientations = newValue.rawValue }
    }
}

@objc @implementation
extension UIWindowScene.GeometryPreferences.Mac {
    /// The null rectangle until set, as the system's preferences start.
    @nonobjc final var frame = CGRect.null

    @objc override init() { super.init() }

    @objc(initWithSystemFrame:) convenience init(systemFrame: CGRect) {
        self.init()
        frame = systemFrame
    }

    @objc(systemFrame) var __systemFrame: CGRect {
        get { frame }
        set { frame = newValue }
    }
}

// MARK: - Window objects

@objc @implementation
extension UISceneSizeRestrictions {
    @objc override init() { super.init() }

    @objc var minimumSize = CGSize.zero
    @objc var maximumSize = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
    @objc var allowsFullScreen = true
}

@objc @implementation
extension UISceneWindowingBehaviors {
    @nonobjc final var canClose = true
    @nonobjc final var canMiniaturize = true

    @objc override init() { super.init() }

    @objc(closable) var isClosable: Bool {
        @objc(isClosable) get { canClose }
        @objc(setClosable:) set { canClose = newValue }
    }

    @objc(miniaturizable) var isMiniaturizable: Bool {
        @objc(isMiniaturizable) get { canMiniaturize }
        @objc(setMiniaturizable:) set { canMiniaturize = newValue }
    }
}

@objc @implementation
@available(iOS 26.0, macCatalyst 26.0, *)
extension UIWindowScene.WindowingControlStyle {
    @nonobjc final var name = ""

    @objc override init() { super.init() }

    @objc(automaticStyle) class var automatic: UIWindowScene.WindowingControlStyle { ControlStyles.automatic }
    @objc(unifiedStyle) class var unified: UIWindowScene.WindowingControlStyle { ControlStyles.unified }
    @objc(minimalStyle) class var minimal: UIWindowScene.WindowingControlStyle { ControlStyles.minimal }

    @objc public override var description: String {
        "<UISceneWindowingControlStyle: \(Unmanaged.passUnretained(self).toOpaque()); \(name)>"
    }

    @nonobjc fileprivate static func make(_ name: String) -> UIWindowScene.WindowingControlStyle {
        let made = UIWindowScene.WindowingControlStyle()
        made.name = name
        return made
    }
}

/// The three styles, each one object.
@available(iOS 26.0, macCatalyst 26.0, *)
private enum ControlStyles {
    nonisolated(unsafe) static let automatic = UIWindowScene.WindowingControlStyle.make("automatic")
    nonisolated(unsafe) static let unified = UIWindowScene.WindowingControlStyle.make("unified")
    nonisolated(unsafe) static let minimal = UIWindowScene.WindowingControlStyle.make("minimal")
}

@objc @implementation
extension UIStatusBarManager {
    @objc override init() { super.init() }

    /// The application's status bar, which every scene shares here.
    @objc var statusBarStyle: UIStatusBarStyle { UIApplication.shared.statusBarStyle }
    @objc(statusBarHidden) var isStatusBarHidden: Bool {
        @objc(isStatusBarHidden) get { UIApplication.shared.isStatusBarHidden }
    }
    @objc var statusBarFrame: CGRect { UIApplication.shared.statusBarFrame }
}

@objc @implementation
extension UIScreenshotService {
    @nonobjc final weak var scene: UIWindowScene?

    @objc override init() { super.init() }

    @objc weak var delegate: (any UIScreenshotServiceDelegate)?
    @objc weak var windowScene: UIWindowScene? { scene }
}

@objc @implementation
extension UIScene.SystemProtectionManager {
    @objc override init() { super.init() }

    /// Nothing here locks or hides apps.
    @objc(userAuthenticationEnabled) var isUserAuthenticationEnabled: Bool {
        @objc(isUserAuthenticationEnabled) get { false }
    }
}

// MARK: - Members of scenes

/// The objects a window scene makes once and keeps.
final class WindowSceneObjects {
    var behaviors: UISceneWindowingBehaviors?
    var statusBar: UIStatusBarManager?
    var screenshots: UIScreenshotService?
    var titlebar: UITitlebar?
    var confirmation: AnyObject?
    weak var itemsSource: (any UIActivityItemsConfigurationProviding)?
}

nonisolated(unsafe) private var sceneObjectsKey: UInt8 = 0

extension UIWindowScene {
    @nonobjc var objects: WindowSceneObjects {
        if let made = objc_getAssociatedObject(self, &sceneObjectsKey) as? WindowSceneObjects { return made }
        let made = WindowSceneObjects()
        objc_setAssociatedObject(self, &sceneObjectsKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }
}

@objc(UIWindowSceneMembers) @implementation
extension UIWindowScene {
    /// The screen's space; none for a scene of no session.
    @objc var coordinateSpace: (any UICoordinateSpace)! { record.session == nil ? nil : UIScreen.main.coordinateSpace }

    /// The place the scene fills; nowhere, in no known orientation, for a scene of no session.
    @objc var effectiveGeometry: UIWindowScene.Geometry {
        guard record.session != nil else { return UIWindowScene.Geometry(frame: .zero, orientation: .unknown, space: nil) }
        return UIWindowScene.Geometry(frame: screen.bounds, orientation: UIApplication.shared.statusBarOrientation, space: coordinateSpace)
    }

    @objc var windowingBehaviors: UISceneWindowingBehaviors? {
        if let made = objects.behaviors { return made }
        let made = UISceneWindowingBehaviors()
        objects.behaviors = made
        return made
    }

    @objc var statusBarManager: UIStatusBarManager? {
        guard record.session != nil else { return nil }
        if let made = objects.statusBar { return made }
        let made = UIStatusBarManager()
        objects.statusBar = made
        return made
    }

    @objc var screenshotService: UIScreenshotService? {
        guard record.session != nil else { return nil }
        if let made = objects.screenshots { return made }
        let made = UIScreenshotService()
        made.scene = self
        objects.screenshots = made
        return made
    }

    /// A Mac window's title bar; an iPhone or iPad scene has none.
    @objc var titlebar: UITitlebar? {
        #if targetEnvironment(macCatalyst)
        guard record.session != nil else { return nil }
        if let made = objects.titlebar { return made }
        let made = UITitlebar()
        objects.titlebar = made
        return made
        #else
        return nil
        #endif
    }

    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc var closureConfirmation: UISceneClosureConfirmation? {
        get { objects.confirmation as? UISceneClosureConfirmation }
        set { objects.confirmation = newValue?.copy() as? UISceneClosureConfirmation }
    }

    @objc weak var activityItemsConfigurationSource: (any UIActivityItemsConfigurationProviding)? {
        get { objects.itemsSource }
        set { objects.itemsSource = newValue }
    }

    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc(displayLinkWithTarget:selector:) func displayLink(target: Any, selector: Selector) -> CADisplayLink? {
        CADisplayLink.displayLink(target: target, selector: selector)
    }
}

nonisolated(unsafe) private var destructionConditionsKey: UInt8 = 0

@objc(UISceneMembers) @implementation
extension UIScene {
    /// There is no launch snapshot to hold back, so these change nothing.
    @objc func extendStateRestoration() {}
    @objc func completeStateRestoration() {}

    @objc var systemProtectionManager: UIScene.SystemProtectionManager? { record.session == nil ? nil : SystemProtection.manager }

    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(destructionConditions) var __destructionConditions: Set<__UISceneDestructionCondition> {
        get { objc_getAssociatedObject(self, &destructionConditionsKey) as? Set<__UISceneDestructionCondition> ?? [] }
        set { objc_setAssociatedObject(self, &destructionConditionsKey, newValue, .OBJC_ASSOCIATION_COPY_NONATOMIC) }
    }
}

/// The one system protection manager, which every scene shares.
@MainActor
private enum SystemProtection {
    static let manager = UIScene.SystemProtectionManager()
}

// MARK: - Windows

nonisolated(unsafe) private var resizesToFitKey: UInt8 = 0

@objc(UIWindowMembers) @implementation
extension UIWindow {
    @objc(canBecomeKeyWindow) var canBecomeKey: Bool { true }

    @objc var canResizeToFitContent: Bool {
        get { (objc_getAssociatedObject(self, &resizesToFitKey) as? Bool) ?? false }
        @objc(setCanResizeToFitContent:) set { objc_setAssociatedObject(self, &resizesToFitKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}
