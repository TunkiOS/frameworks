#if os(macOS)
import Foundation

@objc @implementation
extension NSPressureConfiguration {
    @nonobjc private final let behavior: NSEvent.PressureBehavior

    @objc var pressureBehavior: NSEvent.PressureBehavior { behavior }

    @objc(initWithPressureBehavior:) init(pressureBehavior: NSEvent.PressureBehavior) {
        behavior = pressureBehavior
        super.init()
    }

    /// Nothing here reads the trackpad's configuration, so there is nothing to change.
    @objc func set() {}
}

@objc(NSPressureConfiguration) @implementation
extension NSView {
    @objc var pressureConfiguration: NSPressureConfiguration? {
        get { extras.pressureConfiguration }
        set { extras.pressureConfiguration = newValue }
    }
}
#endif
