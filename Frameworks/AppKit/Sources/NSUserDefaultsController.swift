#if os(macOS)
import Foundation

/// A user defaults controller's values: a key reads the defaults' value, or
/// the initial value for a key the defaults do not have; setting a key
/// writes the defaults.
final class UserDefaultsValues: NSObject {
    weak var controller: NSUserDefaultsController?

    override func value(forKey key: String) -> Any? {
        guard let controller else { return nil }
        return controller.defaults.object(forKey: key) ?? controller.initialValues?[key]
    }

    override func setValue(_ value: Any?, forKey key: String) {
        guard let defaults = controller?.defaults else { return }
        // A view bound both ways sets the value it was just given. With no
        // change there is nothing to tell observers, and telling them would
        // bring the same value back here without end.
        let current = self.value(forKey: key)
        switch (current, value) {
        case (nil, nil): return
        case let (one?, two?) where (one as AnyObject) === (two as AnyObject) || (one as AnyObject).isEqual(two): return
        default: break
        }
        willChangeValue(forKey: key)
        defaults.set(value, forKey: key)
        didChangeValue(forKey: key)
    }

    /// Forgets the defaults' value of the key, observers hearing of it.
    func reset(_ key: String) {
        guard let defaults = controller?.defaults, defaults.object(forKey: key) != nil else { return }
        willChangeValue(forKey: key)
        defaults.removeObject(forKey: key)
        didChangeValue(forKey: key)
    }
}

/// The shared user defaults controller, once made.
private enum SharedDefaultsController {
    nonisolated(unsafe) static var controller: NSUserDefaultsController?
}

@objc @implementation
extension NSUserDefaultsController {
    private var controllerDefaults: UserDefaults = .standard
    private var controllerInitialValues: [String: Any]?
    private var controllerAppliesImmediately = true
    private lazy var controllerValues: UserDefaultsValues = {
        let values = UserDefaultsValues()
        values.controller = self
        return values
    }()

    /// The controller of the standard defaults, made the first time it is asked for.
    @objc(sharedUserDefaultsController) class var shared: NSUserDefaultsController {
        if let controller = SharedDefaultsController.controller { return controller }
        let controller = NSUserDefaultsController(defaults: nil, initialValues: nil)
        SharedDefaultsController.controller = controller
        return controller
    }

    /// Makes a controller of the defaults (the standard ones for nil).
    @objc(initWithDefaults:initialValues:) init(defaults: UserDefaults?, initialValues: [String: Any]?) {
        controllerDefaults = defaults ?? .standard
        controllerInitialValues = initialValues
        super.init()
    }

    /// Makes a controller of the standard defaults from an archive.
    @objc public required init?(coder: NSCoder) {
        super.init(coder: coder)
        appliesImmediately = coder.archivedBool("NSAppliesImmediately") ?? true
    }

    /// The defaults.
    @objc var defaults: UserDefaults { controllerDefaults }

    /// The values for keys the defaults do not have.
    @objc var initialValues: [String: Any]? {
        get { controllerInitialValues }
        set { controllerInitialValues = newValue }
    }

    /// Whether changes go to the defaults at once; yes by default.
    @objc var appliesImmediately: Bool {
        get { controllerAppliesImmediately }
        set { controllerAppliesImmediately = newValue }
    }

    /// No changes wait: they go to the defaults as they are made.
    @objc var hasUnappliedChanges: Bool { false }

    /// The object bound views read and write the values through.
    @objc var values: Any { controllerValues }

    /// Nothing to throw away: changes are already in the defaults.
    @objc(revert:) func revert(_ sender: Any?) { discardEditing() }

    /// Writes the defaults out.
    @objc(save:) func save(_ sender: Any?) {
        _ = commitEditing()
        controllerDefaults.synchronize()
    }

    /// Takes the keys with initial values out of the defaults, so that they read their initial values again.
    @objc(revertToInitialValues:) func revertToInitialValues(_ sender: Any?) {
        for key in (controllerInitialValues ?? [:]).keys { controllerValues.reset(key) }
    }
}
#endif
