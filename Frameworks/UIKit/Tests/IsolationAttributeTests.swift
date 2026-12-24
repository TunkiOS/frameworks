import Foundation
import UIKit

// The isolation, sendability and escaping attributes of the SDK's
// declarations, as a program meets them: the type Swift gives a block
// property whose declarator is on the main actor, blocks the SDK takes
// without letting them escape, and the constants it leaves off the main
// actor inside classes that are on it. The diagnostics themselves are pinned
// in Tests/Headers/IsolationAttributes.swift, and the string constants are
// read in Tests/Swift6/ConstantsAwayFromMainActor.swift, which is type-checked
// in the Swift 6 language mode. Values were recorded from the system's UIKit
// on Mac Catalyst 27.0; the same program runs against it.

private final class Tally { var count = 0 }

/// Compiles only when the variable has exactly the type named: it is passed
/// `inout`, so Swift converts neither a function value nor anything else.
private func sameType<T>(_: inout T, _: T.Type) -> Bool { true }

@MainActor private func testExpandedStatusBlock() {
    let object = NSObject()
    check(object.accessibilityExpandedStatusBlock == nil, "an object starts without an expanded status block")
    // Not Sendable, so only a closure on the main actor may keep it.
    let tally = Tally()
    object.accessibilityExpandedStatusBlock = { tally.count += 1; return .expanded }
    var block = object.accessibilityExpandedStatusBlock
    check(sameType(&block, Optional<@MainActor @Sendable () -> UIAccessibility.ExpandedStatus>.self),
          "the block is a main-actor, Sendable function")
    check(block?() == .expanded && tally.count == 1, "the block set is the block read: \(tally.count)")
    object.accessibilityExpandedStatusBlock = nil
    check(object.accessibilityExpandedStatusBlock == nil, "and it can be taken away again")
}

private final class AttributeRecorder: NSObject, UIResponderStandardEditActions {
    var converted: [NSAttributedString.Key: Any] = [:]
    func updateTextAttributes(conversionHandler: ([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any]) {
        converted = conversionHandler([.kern: 1])
    }
}

/// The handler is not `@escaping` here, so this compiles only while the
/// protocol's method takes a block that does not escape.
@MainActor private func convert(_ target: any UIResponderStandardEditActions,
                                with handler: ([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any]) {
    target.updateTextAttributes?(conversionHandler: handler)
}

/// The same for the placeholder contexts of collection and table view drops.
@MainActor private func commit(_ context: any UICollectionViewDropPlaceholderContext, with updates: (IndexPath) -> Void) -> Bool {
    context.commitInsertion(dataSourceUpdates: updates)
}

@MainActor private func commit(_ context: any UITableViewDropPlaceholderContext, with updates: (IndexPath) -> Void) -> Bool {
    context.commitInsertion(dataSourceUpdates: updates)
}

@MainActor private func testBlocksThatDoNotEscape() {
    let recorder = AttributeRecorder()
    var calls = 0
    convert(recorder) { attributes in
        calls += 1
        var changed = attributes
        changed[.kern] = 2
        return changed
    }
    check(calls == 1 && recorder.converted[.kern] as? Int == 2,
          "a conversion handler is called before the method returns: \(calls) \(recorder.converted)")
}

private final class Answer: @unchecked Sendable { var strings: [String] = [] }

/// Runs the body away from the main actor, on the shared pool, and waits for
/// what it gives.
private func awayFromMainActor(_ body: @escaping @Sendable () async -> [String]) -> [String] {
    let answer = Answer()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        answer.strings = await body()
        done.signal()
    }
    done.wait()
    return answer.strings
}

/// That the string constants are reached without the main actor is pinned
/// where `constantsAwayFromMainActor()` is written; here, only their values.
private func testNonisolatedConstants() {
    let strings = awayFromMainActor { await constantsAwayFromMainActor() }
    check(strings == ["app-settings:", "UIKeyboardFrameEndUserInfoKey", "UITextFieldEndEditingReasonKey"],
          "the string constants of main-actor classes are read away from the main actor: \(strings)")
    // Swift gives no diagnostic about a notification name read off the main
    // actor, whether the header marks it nonisolated or not, so these check
    // the values alone, from another queue.
    var names: [String] = []
    DispatchQueue(label: "isolation-attribute-tests").sync {
        names = [UIResponder.keyboardWillShowNotification.rawValue, UIScreen.modeDidChangeNotification.rawValue,
                 UITextField.textDidChangeNotification.rawValue, UIAccessibility.voiceOverStatusDidChangeNotification.rawValue,
                 UIContentSizeCategory.didChangeNotification.rawValue]
    }
    check(names == ["UIKeyboardWillShowNotification", "UIScreenModeDidChangeNotification", "UITextFieldTextDidChangeNotification",
                    "UIAccessibilityVoiceOverTouchStatusChanged", "UIContentSizeCategoryDidChangeNotification"],
          "the notification names are read from another queue: \(names)")
}

func runIsolationAttributeTests() {
    MainActor.assumeIsolated {
        testExpandedStatusBlock()
        testBlocksThatDoNotEscape()
    }
    testNonisolatedConstants()
}
