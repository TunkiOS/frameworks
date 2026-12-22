#if os(macOS)
import AppKitPrivate
import Foundation

private final class CustomRotorState {
    var type = NSAccessibilityCustomRotor.RotorType.custom
    var label = ""
    weak var searchDelegate: NSAccessibilityCustomRotorItemSearchDelegate?
    weak var loadingDelegate: NSAccessibilityElementLoading?
}

@objc @implementation
extension NSAccessibilityCustomRotor {
    @nonobjc private var rotor = CustomRotorState()

    /// A custom rotor with the label given.
    @objc(initWithLabel:itemSearchDelegate:) init(label: String, itemSearchDelegate: NSAccessibilityCustomRotorItemSearchDelegate) {
        super.init()
        rotor.label = label
        rotor.searchDelegate = itemSearchDelegate
    }

    /// A rotor of a standard kind, labelled with the kind's name.
    @objc(initWithRotorType:itemSearchDelegate:) init(rotorType: NSAccessibilityCustomRotor.RotorType,
                                                       itemSearchDelegate: NSAccessibilityCustomRotorItemSearchDelegate) {
        super.init()
        rotor.type = rotorType
        rotor.label = AccessibilityRotorNames.label(forType: rotorType.rawValue) ?? ""
        rotor.searchDelegate = itemSearchDelegate
    }

    /// The kind; changing it leaves the label as it was.
    @objc var type: NSAccessibilityCustomRotor.RotorType {
        get { rotor.type }
        set { rotor.type = newValue }
    }

    /// The words the user is shown.
    @objc var label: String {
        get { rotor.label }
        set { rotor.label = newValue }
    }

    /// The object asked for items; held weakly.
    @objc weak var itemSearchDelegate: NSAccessibilityCustomRotorItemSearchDelegate? {
        get { rotor.searchDelegate }
        set { rotor.searchDelegate = newValue }
    }

    /// The object that makes elements from tokens; held weakly.
    @objc weak var itemLoadingDelegate: NSAccessibilityElementLoading? {
        get { rotor.loadingDelegate }
        set { rotor.loadingDelegate = newValue }
    }
}

private final class ItemResultState {
    weak var target: NSAccessibilityElementProtocol?
    var token: (any NSSecureCoding & NSObjectProtocol)?
    var range = NSRange(location: NSNotFound, length: 0)
    var customLabel: String?
}

@objc @implementation
extension NSAccessibilityCustomRotor.ItemResult {
    @nonobjc private var result = ItemResultState()

    /// A result that is an element.
    @objc(initWithTargetElement:) init(targetElement: NSAccessibilityElementProtocol) {
        super.init()
        result.target = targetElement
    }

    /// A result that stands for an element by a token.
    @objc(initWithItemLoadingToken:customLabel:) init(itemLoadingToken: any NSSecureCoding & NSObjectProtocol, customLabel: String) {
        super.init()
        result.token = itemLoadingToken
        result.customLabel = customLabel
    }

    /// The element; held weakly.
    @objc weak var targetElement: NSAccessibilityElementProtocol? { result.target }

    /// The token.
    @objc var itemLoadingToken: (any NSSecureCoding & NSObjectProtocol)? { result.token }

    /// The part of the text found; NSNotFound unless set.
    @objc var targetRange: NSRange {
        get { result.range }
        set { result.range = newValue }
    }

    /// Words for the result; none unless set.
    @objc var customLabel: String? {
        get { result.customLabel }
        set { result.customLabel = newValue }
    }
}
#endif
