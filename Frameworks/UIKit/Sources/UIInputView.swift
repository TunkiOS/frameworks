import Foundation
import CoreGraphics
import ObjectiveC

// Input views, their controllers, the keyboard layout guide and a
// responder's input views. There is no software keyboard here: a keyboard
// extension's document proxy has no document, the keyboard never shows, and
// the keyboard layout guide sits below the safe area.

@objc @implementation
extension UIInputView {
    @nonobjc final var style = UIInputViewStyle.default
    @nonobjc final var selfSizing = false

    @objc(initWithFrame:inputViewStyle:) init(frame: CGRect, inputViewStyle: UIInputViewStyle) {
        style = inputViewStyle
        super.init(frame: frame)
    }

    /// A view with the default look.
    @objc(initWithFrame:) override convenience init(frame: CGRect) {
        self.init(frame: frame, inputViewStyle: .default)
    }

    /// QUIRK: an archived input view comes back with the default look; observed through the class's public
    /// initializers on Mac Catalyst 27.0.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        style = UIInputViewStyle(rawValue: coder.decodeInteger(forKey: "UIInputViewStyle")) ?? .default
        super.init(frame: .zero)
    }

    @objc var inputViewStyle: UIInputViewStyle { style }

    @objc var allowsSelfSizing: Bool {
        get { selfSizing }
        set { selfSizing = newValue }
    }
}

@objc @implementation
extension UIInputViewController {
    @nonobjc final let controllerValues = InputViewControllerValues()

    /// Makes a controller with no nib.
    @objc override init() {
        super.init(nibName: nil, bundle: nil)
    }

    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(nibName: nil, bundle: nil)
    }

    /// The view is an input view.
    @objc public override func loadView() {
        view = UIInputView(frame: .zero, inputViewStyle: .default)
    }

    /// QUIRK: the input view is the controller's view, made when first asked for; observed on Mac Catalyst 27.0,
    /// pinned by TextInputTests.
    @objc public override var inputView: UIInputView? {
        get { view as? UIInputView }
        set { view = newValue }
    }

    @objc var textDocumentProxy: any UITextDocumentProxy { controllerValues.proxy }

    /// QUIRK: outside a keyboard extension the language stays nil whatever is set; observed on Mac Catalyst 27.0,
    /// pinned by TextInputTests.
    @objc var primaryLanguage: String? {
        get { nil }
        set {}
    }

    @objc var hasDictationKey: Bool {
        get { controllerValues.dictationKey }
        set { controllerValues.dictationKey = newValue }
    }

    /// QUIRK: a controller outside a keyboard extension has full access and needs a switch key; observed on Mac
    /// Catalyst 27.0, pinned by TextInputTests.
    @objc var hasFullAccess: Bool { true }
    @objc var needsInputModeSwitchKey: Bool { true }

    /// Ends editing in the key window, which puts any keyboard away.
    @objc func dismissKeyboard() {
        UIApplication.shared.keyWindow?.endEditing(true)
    }

    /// There is only one keyboard of text here, so switching changes nothing.
    @objc func advanceToNextInputMode() {}

    /// A touch on the switch key; with one keyboard there is nothing to switch to.
    @objc(handleInputModeListFromView:withEvent:) func handleInputModeList(from view: UIView, with event: UIEvent) {}

    /// QUIRK: the lexicon comes later on the main queue, empty when there is no lexicon service; observed on Mac
    /// Catalyst 27.0, pinned by TextInputTests.
    @objc(requestSupplementaryLexiconWithCompletion:) func requestSupplementaryLexicon(completion completionHandler: @escaping (UILexicon) -> Void) {
        DispatchQueue.main.async { completionHandler(UILexicon()) }
    }

    @objc(selectionWillChange:) func selectionWillChange(_ textInput: (any UITextInput)?) {}
    @objc(selectionDidChange:) func selectionDidChange(_ textInput: (any UITextInput)?) {}
    @objc(textWillChange:) func textWillChange(_ textInput: (any UITextInput)?) {}
    @objc(textDidChange:) func textDidChange(_ textInput: (any UITextInput)?) {}
    #if !targetEnvironment(macCatalyst)
    @available(iOS 18.4, *)
    @objc(conversationContext:didChange:) func conversationContext(_ context: UIConversationContext?, didChange textInput: (any UITextInput)?) {}
    #endif
}

/// A controller's values, in an object of their own.
final class InputViewControllerValues {
    let proxy = DetachedDocumentProxy()
    var dictationKey = false
}

/// The document proxy of a keyboard that types into no document: it has no text, and typing changes nothing.
final class DetachedDocumentProxy: NSObject, UITextDocumentProxy {
    let documentIdentifier = UUID()
    var documentContextBeforeInput: String? { nil }
    var documentContextAfterInput: String? { nil }
    var selectedText: String? { nil }
    var documentInputMode: UITextInputMode? { nil }
    var hasText: Bool { false }
    func insertText(_ text: String) {}
    func deleteBackward() {}
    func adjustTextPosition(byCharacterOffset offset: Int) {}
    func setMarkedText(_ markedText: String, selectedRange: NSRange) {}
    func unmarkText() {}
}

@objc @implementation
extension UIKeyboardLayoutGuide {
    @nonobjc final let keyboardValues = KeyboardGuideValues()

    override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    @objc var followsUndockedKeyboard: Bool {
        get { keyboardValues.followsUndocked }
        set { keyboardValues.followsUndocked = newValue }
    }

    /// QUIRK: NO at first; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc var usesBottomSafeArea: Bool {
        get { keyboardValues.usesBottomSafeArea }
        set {
            keyboardValues.usesBottomSafeArea = newValue
            keyboardValues.placement?.updateTop(usesSafeArea: newValue)
        }
    }

    @objc var keyboardDismissPadding: CGFloat {
        get { keyboardValues.dismissPadding }
        set { keyboardValues.dismissPadding = newValue }
    }
}

/// A keyboard guide's values, in an object of their own.
final class KeyboardGuideValues {
    var followsUndocked = false
    var usesBottomSafeArea = false
    var dismissPadding: CGFloat = 0
    var placement: KeyboardGuidePlacement?
}

/// The constraints that place a keyboard guide in its view while the keyboard is away: across the view, from the
/// bottom of the view (or, when the guide uses it, of the safe area) to the view's bottom.
final class KeyboardGuidePlacement {
    weak var guide: UIKeyboardLayoutGuide?
    weak var view: UIView?
    var top: NSLayoutConstraint?

    init(guide: UIKeyboardLayoutGuide, view: UIView) {
        self.guide = guide
        self.view = view
        let sides = [guide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                     guide.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                     guide.bottomAnchor.constraint(equalTo: view.bottomAnchor)]
        NSLayoutConstraint.activate(sides)
        updateTop(usesSafeArea: false)
    }

    func updateTop(usesSafeArea: Bool) {
        guard let guide, let view else { return }
        top?.isActive = false
        let anchor = usesSafeArea ? view.safeAreaLayoutGuide.bottomAnchor : view.bottomAnchor
        top = guide.topAnchor.constraint(equalTo: anchor)
        top?.isActive = true
    }
}

private nonisolated(unsafe) var keyboardGuideKey: UInt8 = 0
private nonisolated(unsafe) var assistantItemKey: UInt8 = 0

@objc(UIKeyboardLayoutGuide) @implementation
extension UIView {
    /// QUIRK: one guide for each view, named "UIViewKeyboardLayoutGuide"; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc var keyboardLayoutGuide: UIKeyboardLayoutGuide {
        if let guide = objc_getAssociatedObject(self, &keyboardGuideKey) as? UIKeyboardLayoutGuide { return guide }
        let guide = UIKeyboardLayoutGuide()
        guide.identifier = "UIViewKeyboardLayoutGuide"
        objc_setAssociatedObject(self, &keyboardGuideKey, guide, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        addLayoutGuide(guide)
        guide.keyboardValues.placement = KeyboardGuidePlacement(guide: guide, view: self)
        return guide
    }
}

@objc(UIResponderInputViews) @implementation
extension UIResponder {
    @objc var inputView: UIView? { nil }
    @objc var inputAccessoryView: UIView? { nil }

    /// One assistant item for each responder, made when first asked for.
    @objc var inputAssistantItem: UITextInputAssistantItem {
        if let item = objc_getAssociatedObject(self, &assistantItemKey) as? UITextInputAssistantItem { return item }
        let item = UITextInputAssistantItem()
        objc_setAssociatedObject(self, &assistantItemKey, item, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return item
    }

    @objc var inputViewController: UIInputViewController? { nil }
    @objc var inputAccessoryViewController: UIInputViewController? { nil }

    /// The current keyboard while the responder is first and takes text.
    @objc var textInputMode: UITextInputMode? {
        guard isFirstResponder, self is any UIKeyInput else { return nil }
        return UITextInputMode.activeInputModes.first
    }

    @objc var textInputContextIdentifier: String? { nil }

    /// Nothing is remembered, so there is nothing to forget.
    @objc(clearTextInputContextIdentifier:) class func clearTextInputContextIdentifier(_ identifier: String) {}
}
