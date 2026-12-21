#if os(macOS)
import Foundation

// Slider accessories: an image at an end of a slider and the behavior that
// runs when it is pressed. The standard behaviors act on the slider the
// accessory is attached to; the others send a message or call a block.

@objc @implementation
extension NSSliderAccessory {
    private var accessoryImage: NSImage?
    private var accessoryBehavior = NSSliderAccessoryBehavior.automatic
    private var accessoryEnabled = true
    /// The slider the accessory sits on; not retained.
    @nonobjc weak final var attachedSlider: NSSlider?
    /// Whether the accessory is at the minimum's end of its slider.
    @nonobjc final var isAtMinimum = true

    /// Makes an enabled accessory with no image and the automatic behavior.
    @objc override init() { super.init() }

    /// An enabled accessory with the image and the automatic behavior.
    @objc(accessoryWithImage:) class func accessory(image: NSImage) -> NSSliderAccessory {
        let accessory = NSSliderAccessory()
        accessory.accessoryImage = image
        return accessory
    }

    /// What pressing the accessory does.
    @objc var behavior: NSSliderAccessoryBehavior {
        get { accessoryBehavior }
        set { accessoryBehavior = newValue.copy() as! NSSliderAccessoryBehavior }
    }
    /// Whether the accessory can be pressed.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { accessoryEnabled }
        set { accessoryEnabled = newValue }
    }

    /// Makes an accessory from an archive: its image, behavior and enabled state.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        accessoryImage = coder.decodeObject(forKey: "NSImage") as? NSImage
        if let behavior = coder.decodeObject(forKey: "NSBehavior") as? NSSliderAccessoryBehavior { accessoryBehavior = behavior }
        accessoryEnabled = coder.containsValue(forKey: "NSEnabled") ? coder.decodeBool(forKey: "NSEnabled") : true
        super.init()
    }

    /// Archives the image, behavior and enabled state.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(accessoryImage, forKey: "NSImage")
        coder.encode(accessoryBehavior, forKey: "NSBehavior")
        coder.encode(accessoryEnabled, forKey: "NSEnabled")
    }
}

@objc @implementation
extension NSSliderAccessoryBehavior {
    /// What the behavior does.
    private enum Kind {
        case automatic, step, reset
        case message(target: AnyObject?, action: Selector)
        case handler((NSSliderAccessory) -> Void)
    }
    @nonobjc private final var behaviorKind = Kind.automatic

    /// Makes an automatic behavior.
    @objc override init() { super.init() }

    /// The behavior of a new accessory: to the accessory's end.
    @objc(automaticBehavior) class var automatic: NSSliderAccessoryBehavior { standard(.automatic) }
    /// A step toward the accessory's end.
    @objc(valueStepBehavior) class var valueStep: NSSliderAccessoryBehavior { standard(.step) }
    /// Straight to the accessory's end.
    @objc(valueResetBehavior) class var valueReset: NSSliderAccessoryBehavior { standard(.reset) }

    @nonobjc private static func standard(_ kind: Kind) -> NSSliderAccessoryBehavior {
        let behavior = NSSliderAccessoryBehavior()
        behavior.behaviorKind = kind
        return behavior
    }

    /// Sends the action to the target.
    @objc(behaviorWithTarget:action:) class func behavior(target: Any?, action: Selector) -> NSSliderAccessoryBehavior {
        standard(.message(target: target as AnyObject?, action: action))
    }

    /// Calls the block.
    @objc(behaviorWithHandler:) class func behavior(handler: @escaping (NSSliderAccessory) -> Void) -> NSSliderAccessoryBehavior {
        standard(.handler(handler))
    }

    /// Runs the behavior. A standard one moves the accessory's slider and sends its action: a step is a tenth of the range, or the alternate increment when there is one.
    /// QUIRK: the automatic behavior moves the slider to the accessory's end like the reset one, a step is a tenth of the range when the alternate increment is 0, the value stays in the range, and a target-action behavior sends itself as the sender; observed on macOS 27.0.1, pinned by ControlFillTests.
    @objc(handleAction:) func handleAction(_ sender: NSSliderAccessory) {
        switch behaviorKind {
        case let .message(target, action):
            _ = NSApplication.shared.sendAction(action, to: target, from: self)
        case let .handler(block):
            block(sender)
        case .automatic, .reset, .step:
            guard let slider = sender.attachedSlider else { return }
            let low = slider.minValue, high = slider.maxValue
            let end = sender.isAtMinimum ? low : high
            if case .step = behaviorKind {
                let step = slider.altIncrementValue > 0 ? slider.altIncrementValue : (high - low) / 10
                let moved = slider.doubleValue + (sender.isAtMinimum ? -step : step)
                slider.doubleValue = min(max(moved, min(low, high)), max(low, high))
            } else {
                slider.doubleValue = end
            }
            _ = slider.sendAction(slider.action, to: slider.target)
        }
    }

    /// Standard behaviors of the same kind are equal; the others only to themselves.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSSliderAccessoryBehavior else { return false }
        switch (behaviorKind, other.behaviorKind) {
        case (.automatic, .automatic), (.step, .step), (.reset, .reset): return true
        default: return other === self
        }
    }

    /// The same for equal behaviors.
    @objc public override var hash: Int {
        switch behaviorKind {
        case .automatic: return 1
        case .step: return 2
        case .reset: return 3
        default: return ObjectIdentifier(self).hashValue
        }
    }

    /// A behavior does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Makes a standard behavior from an archive; the others cannot be archived and come back automatic.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        switch coder.decodeInteger(forKey: "NSKind") {
        case 2: behaviorKind = .step
        case 3: behaviorKind = .reset
        default: behaviorKind = .automatic
        }
        super.init()
    }

    /// Archives the kind of a standard behavior.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        switch behaviorKind {
        case .step: coder.encode(2, forKey: "NSKind")
        case .reset: coder.encode(3, forKey: "NSKind")
        default: coder.encode(1, forKey: "NSKind")
        }
    }
}
#endif
