import Foundation
import UIKitPrivate

/// A responder that does something of its own with keys, before text, focus and key commands get them. Asked of
/// the first responder and of the focused item.
@MainActor
protocol KeyEventHandling: AnyObject {
    /// Handles a key that went down, or that is held and repeats; whether it did.
    func handleKey(_ stroke: KeyStroke) -> Bool
    /// Whether holding a key it handled does its work again.
    func repeatsKey(_ stroke: KeyStroke) -> Bool
}

extension KeyEventHandling {
    /// Every key repeats, unless the responder says otherwise.
    func repeatsKey(_ stroke: KeyStroke) -> Bool { true }
}

/// Hands presses to their recognizers and responders, and does what their keys do by default.
@MainActor
enum KeyDelivery {
    /// The presses of the event being delivered that went all the way up the responder chain.
    private static var unhandled: [UIPress] = []
    /// The key held down whose work repeats.
    private static var held: (press: UIPress, repeats: KeyRepeat)?

    /// The time of the event, or the moment, whose keys are being dealt with.
    private(set) static var now: TimeInterval = 0

    /// What came of a key.
    private enum Outcome { case nothing, done(repeats: Bool) }

    // MARK: Presses

    /// Presses came to the end of the responder chain.
    static func reachedEnd(_ presses: Set<UIPress>) { unhandled.append(contentsOf: presses) }

    /// Ties new presses to their responder and recognizers, then goes through the phases: the recognizers hear of a
    /// press first, then its responder, whatever the recognizers make of it.
    ///
    /// QUIRK: a press ends at the responder it began at, even one that is no longer first responder; and with no
    /// first responder it goes to the view of the controller shown on top. Observed on Mac Catalyst 27.0, pinned
    /// by runPressDeliveryTests.
    static func deliver(_ event: UIPressesEvent, in window: UIWindow) {
        now = event.timestamp
        for press in event.presses where press.pressPhase == .began && press.recognizers == nil && (press.pressWindow ?? window) === window {
            press.pressWindow = window
            press.pressResponder = press.pressResponder ?? responder(in: window)
            GestureEngine.attach(press, event: event)
        }
        for phase in [UIPressPhase.began, .changed, .ended, .cancelled] {
            let own = event.presses.filter { $0.pressWindow === window && $0.pressPhase == phase }
            guard !own.isEmpty else { continue }
            if let current = held, phase != .changed, own.contains(where: { $0 === current.press || (phase == .began && !isModifier($0)) }) { held = nil }
            GestureEngine.feed(phase, Array(own), event: event)
            GestureEngine.settle(event: event)
            unhandled = []
            for (responder, presses) in groups(of: own) {
                switch phase {
                case .began: responder.pressesBegan(presses, with: event)
                case .changed: responder.pressesChanged(presses, with: event)
                case .ended: responder.pressesEnded(presses, with: event)
                default: responder.pressesCancelled(presses, with: event)
                }
            }
            GestureEngine.finish()
            guard phase == .began else { continue }
            let left = unhandled
            unhandled = []
            for press in left where own.contains(press) {
                guard let key = press.key, let responder = press.pressResponder else { continue }
                if case .done(repeats: true) = act(KeyStroke(key), from: responder, in: window) {
                    held = (press, KeyRepeat(downAt: press.pressTimestamp))
                }
            }
        }
    }

    private static func groups(of presses: Set<UIPress>) -> [(UIResponder, Set<UIPress>)] {
        var groups: [(responder: UIResponder, presses: Set<UIPress>)] = []
        for press in presses {
            guard let responder = press.pressResponder else { continue }
            if let index = groups.firstIndex(where: { $0.responder === responder }) {
                groups[index].presses.insert(press)
            } else {
                groups.append((responder, [press]))
            }
        }
        return groups.map { ($0.responder, $0.presses) }
    }

    /// Whether the press is of a modifier key, which types nothing and stops no other key from repeating.
    private static func isModifier(_ press: UIPress) -> Bool {
        press.key.map { (0xE0...0xE7).contains($0.keyValues.keyCode) } ?? false
    }

    /// Does the work of a held key again when it is due.
    static func advance(to time: TimeInterval) {
        guard var current = held, let window = current.press.pressWindow, let key = current.press.key else { return }
        guard current.repeats.isDue(at: time) else { return }
        now = time
        held = current
        let target = responder(in: window)
        // A menu that opened or closed since the key went down ends its work: the key was not meant for what has the keys now.
        guard target as? MenuPresentation === current.press.pressResponder as? MenuPresentation,
              case .done(repeats: true) = act(KeyStroke(key), from: target, in: window) else {
            held = nil
            return
        }
    }

    /// The responder keys go to in a window: a menu that is open there, its first responder, or the view of the
    /// controller shown on top.
    static func responder(in window: UIWindow) -> UIResponder {
        if let menu = MenuPresentation.open(in: window) { return menu }
        if let first = window.windowRecord.firstResponder { return first }
        if let first = FirstResponder.global, ((first as? UIViewController)?.viewIfLoaded?.window ?? window) === window { return first }
        return topController(in: window)?.viewIfLoaded ?? window
    }

    /// The controller shown on top in a window: the last one presented, and in it the one a container shows.
    static func topController(in window: UIWindow) -> UIViewController? {
        var current = window.windowRecord.root
        while let controller = current {
            let inner: UIViewController?
            if let presented = controller.presentedViewController {
                inner = presented
            } else if let navigation = controller as? UINavigationController {
                inner = navigation.topViewController
            } else if let tabs = controller as? UITabBarController {
                inner = tabs.selectedViewController
            } else {
                inner = controller.children.last
            }
            guard let inner, inner.viewIfLoaded?.window === window else { return controller }
            current = inner
        }
        return nil
    }

    // MARK: Keys

    /// Does what a key does by default, the first of these that applies: something of the responder's or the
    /// focused item's own; a key command that asks to go before the system; text; a move of focus; another key
    /// command; a command of the main menu; and text for a responder that only takes characters.
    ///
    /// QUIRK: the text system takes its keys before a key command that does not ask for priority, where a responder
    /// that is only a `UIKeyInput` gets what no command takes; observed on Mac Catalyst 27.0, pinned by
    /// runKeyInputTests.
    private static func act(_ stroke: KeyStroke, from responder: UIResponder, in window: UIWindow) -> Outcome {
        if let own = responder as? any KeyEventHandling, own.handleKey(stroke) { return .done(repeats: own.repeatsKey(stroke)) }
        let focused = window.windowScene?.focusSystem?.focusedItem
        if focused !== responder, let own = focused as? any KeyEventHandling, own.handleKey(stroke) { return .done(repeats: own.repeatsKey(stroke)) }

        let command = command(for: stroke, from: responder)
        if let command, command.wantsPriorityOverSystemBehavior, perform(command, command.action, from: responder) {
            return .done(repeats: repeats(command))
        }
        let modifiers = stroke.modifiers & (KeyStroke.command | KeyStroke.control | KeyStroke.alternate)
        let movesFocus = stroke.isTab && modifiers == 0
        if let input = responder as? UIResponder & UITextInput, let edit = stroke.edit, !(movesFocus && input is UITextField), takes(edit, input) {
            KeyTextInput.perform(edit, in: input)
            return .done(repeats: stroke.repeatsInText)
        }
        if movesFocus, !(responder is any UIKeyInput) || responder is UITextField {
            if FocusMovement.move(stroke.modifiers & KeyStroke.shift != 0 ? .previous : .next, in: window) { return .done(repeats: true) }
        } else if let arrow = stroke.arrow, modifiers | (stroke.modifiers & KeyStroke.shift) == 0 {
            let direction: FocusDirection = switch arrow { case .up: .up; case .down: .down; case .left: .left; case .right: .right }
            if FocusMovement.move(direction, in: window) { return .done(repeats: true) }
        }
        if let command {
            if !command.wantsPriorityOverSystemBehavior, perform(command, command.action, from: responder) { return .done(repeats: repeats(command)) }
        } else if let menu = UIMenuSystem.main._compatRootMenu, let (command, action) = menuCommand(for: stroke, in: menu),
                  perform(command, action, from: responder) {
            return .done(repeats: repeats(command))
        }
        guard !(responder is any UITextInput), let input = responder as? any UIKeyInput else { return .nothing }
        switch stroke.edit {
        case let .insert(text): input.insertText(text)
        case .deleteBackward: input.deleteBackward()
        default: return .nothing
        }
        return .done(repeats: stroke.repeatsInText)
    }

    /// Whether the text input takes the edit: a text view that cannot be edited only moves its selection.
    private static func takes(_ edit: KeyStroke.Edit, _ input: UIResponder & UITextInput) -> Bool {
        if case .move = edit { return true }
        return (input as? UITextView)?.isEditable ?? true
    }

    // MARK: Commands

    /// The first command of the responder, or of the nearest one up the chain, whose keys the stroke is.
    private static func command(for stroke: KeyStroke, from responder: UIResponder) -> UIKeyCommand? {
        var current: UIResponder? = responder
        while let next = current {
            if let found = next.keyCommands?.first(where: { $0.matches(stroke, modifiers: $0.modifierFlags) }) { return found }
            current = next.next
        }
        return nil
    }

    /// The first command in a menu whose keys the stroke is, or one of whose alternates it is, and the action it
    /// stands for.
    private static func menuCommand(for stroke: KeyStroke, in menu: UIMenu) -> (UIKeyCommand, Selector?)? {
        for element in menu.children {
            if let submenu = element as? UIMenu {
                if let found = menuCommand(for: stroke, in: submenu) { return found }
            } else if let command = element as? UIKeyCommand {
                if command.matches(stroke, modifiers: command.modifierFlags) { return (command, command.action) }
                if let alternate = command.alternates.first(where: { command.matches(stroke, modifiers: command.modifierFlags.union($0.modifierFlags)) }) {
                    return (command, alternate.action)
                }
            }
        }
        return nil
    }

    /// Sends a command's action to the first responder up the chain that can perform it, once that has had its say
    /// about the command; whether it was sent.
    ///
    /// QUIRK: the search starts at the responder the key went to, not at the one that has the command; the target
    /// validates the command, and one it disables is not sent, while a hidden one is; and when nothing performs the
    /// first command that matches, no other is tried. Observed on Mac Catalyst 27.0, pinned by runKeyCommandTests.
    private static func perform(_ command: UIKeyCommand, _ action: Selector?, from responder: UIResponder) -> Bool {
        guard let action, let target = responder.target(forAction: action, withSender: command) else { return false }
        (target as? UIResponder)?.validate(command)
        guard !command.attributes.contains(.disabled) else { return false }
        return UIApplication.shared.sendAction(action, to: target, from: command, for: nil)
    }

    /// Whether holding the keys performs the command again: always, unless the command says it is not repeatable.
    private static func repeats(_ command: UIKeyCommand) -> Bool {
        // The record has the behavior's raw value, as the type is newer than key commands are; 2 is not repeatable.
        command.commandRecord.repeatBehavior != 2
    }
}

extension KeyStroke {
    /// The stroke of a key.
    init(_ key: UIKey) {
        self.init(usage: key.keyValues.keyCode, characters: key.characters, plain: key.charactersIgnoringModifiers, modifiers: key.keyValues.modifierFlags)
    }
}

extension UIKeyCommand {
    /// Whether the stroke is the command's input with the modifier keys.
    @nonobjc fileprivate func matches(_ stroke: KeyStroke, modifiers: UIKeyModifierFlags) -> Bool {
        stroke.matches(input: input ?? "", modifiers: modifiers.rawValue)
    }
}
