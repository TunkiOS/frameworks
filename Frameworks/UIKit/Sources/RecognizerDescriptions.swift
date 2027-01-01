import Foundation
import UIKitPrivate

// What gesture recognizers print for themselves. The text is put together in UIKitPrivate; here are the values that go in
// it.
//
// QUIRK: none of this is documented. The words and their order were observed on Mac Catalyst 27.0 by reading `description`
// of recognizers with one value changed at a time, and are pinned by runGestureDescriptionTests.

extension UIGestureRecognizer {
    /// The recognizer's line, with the recognizers it waits for and those that wait for it.
    @nonobjc final var describedInFull: String {
        var text = describedAlone
        text.mustFail = record.requirements.compactMap { $0.value?.describedAlone.line }
        text.mustFailFor = record.dependents.compactMap { $0.value?.describedAlone.line }
        return text.line
    }

    /// The recognizer's own values.
    @nonobjc private final var describedAlone: RecognizerDescription {
        func named(_ object: AnyObject) -> RecognizerDescription.Object {
            .init(name: NSStringFromClass(type(of: object)), address: addressNumber(object))
        }
        var text = RecognizerDescription(object: named(self), number: record.number, state: state.rawValue)
        text.label = name
        text.baseClass = Self.systemClassName
        text.isEnabled = isEnabled
        text.cancelsTouches = cancelsTouchesInView
        text.delaysBegan = delaysTouchesBegan
        text.delaysEnded = delaysTouchesEnded
        text.view = view.map(named)
        text.targets = record.targets.map { (NSStringFromSelector($0.action), $0.object.map(named) ?? .init(name: nil, address: 0)) }
        switch self {
        case let tap as UITapGestureRecognizer:
            text.details = RecognizerDescription.counts(taps: tap.numberOfTapsRequired, touches: tap.numberOfTouchesRequired)
            if tap.buttonMaskRequired != .primary { text.details.append(("buttonMaskRequired", "\(tap.buttonMaskRequired.rawValue)")) }
        case let press as UILongPressGestureRecognizer:
            text.details = RecognizerDescription.counts(taps: press.numberOfTapsRequired, touches: press.numberOfTouchesRequired)
                + RecognizerDescription.duration(press.minimumPressDuration)
        case let swipe as UISwipeGestureRecognizer:
            text.details = RecognizerDescription.counts(taps: nil, touches: swipe.numberOfTouchesRequired)
                + RecognizerDescription.directions(swipe.direction.rawValue)
        default: break
        }
        return text
    }

    /// The class of UIKit's that a program's class is made from; none for UIKit's own classes.
    @nonobjc private static var systemClassName: String? {
        func isHere(_ type: AnyClass) -> Bool {
            guard let image = class_getImageName(type), let here = class_getImageName(UIGestureRecognizer.self) else { return false }
            return strcmp(image, here) == 0
        }
        if isHere(self) { return nil }
        var type: AnyClass? = class_getSuperclass(self)
        while let found = type, !isHere(found) { type = class_getSuperclass(found) }
        return type.map(NSStringFromClass)
    }
}
