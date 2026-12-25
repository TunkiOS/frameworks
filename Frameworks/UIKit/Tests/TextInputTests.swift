import Foundation
import UIKit
import ImageIO

// Text input objects, the standard editing actions of text fields and text
// views, the edit menu and the menu controller. Expectations were recorded
// by running the same calls against the system's UIKit on Mac Catalyst
// (Darwin 27.0), where no window can be shown outside a running
// application; values marked QUIRK are ones the documentation does not give.

func runTextInputAndEditingTests() {
    preferUIKitTextCategories()
    runTextInputObjectTests()
    runTextEditActionTests()
    runEditMenuTests()
    runInputViewTests()
    runSearchTextFieldTests()
    runShadowAndAttachmentTests()
    runTextInteractionTests()
    runFontDrawingTests()
    runTextItemAndWritingToolsTests()
    runAttributedDocumentTests()
    runDragPreviewRendererTests()
}

private func runTextInputObjectTests() {
    let modes = UITextInputMode.activeInputModes
    check(modes.count == 2 && modes.last?.primaryLanguage == "emoji", "QUIRK: the active modes are a language's keyboard and the emoji keyboard")
    check(modes.first?.primaryLanguage?.isEmpty == false, "the first mode has a language")
    check(UIResponder().textInputMode == nil && UITextField().textInputMode == nil, "a responder that is not editing has no input mode")
    check(UIResponder().inputView == nil && UIResponder().inputAccessoryView == nil && UIResponder().inputViewController == nil, "a responder has no input views")

    let item = UITextInputAssistantItem()
    check(item.allowsHidingShortcuts && item.leadingBarButtonGroups.isEmpty && item.trailingBarButtonGroups.isEmpty, "a new assistant item allows hiding and has no groups")
    let field = UITextField()
    check(field.inputAssistantItem === field.inputAssistantItem, "a field keeps one assistant item")

    let context = UITextInputContext.current()
    check(context != nil && context !== UITextInputContext.current(), "QUIRK: each call makes a new input context")
    check(context?.isPencilInputExpected == false && context?.isDictationInputExpected == false && context?.isHardwareKeyboardInputExpected == false, "a context expects nothing")

    let rules = UITextInputPasswordRules(descriptor: "required: upper; minlength: 8;")
    check(rules.passwordRulesDescriptor == "required: upper; minlength: 8;", "the descriptor is kept")
    check((rules.copy() as AnyObject) !== rules, "QUIRK: a copy of password rules is a new object")
    check(rules.isEqual(UITextInputPasswordRules(descriptor: "required: upper; minlength: 8;")), "rules with the same descriptor are equal")
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: rules, requiringSecureCoding: true),
       let read = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UITextInputPasswordRules.self, from: data) {
        check(read.passwordRulesDescriptor == rules.passwordRulesDescriptor, "rules come back from a secure archive")
        let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        let objects = plist?["$objects"] as? [Any] ?? []
        check(objects.contains { ($0 as? [String: Any])?["passwordRulesDescriptor"] != nil }, "QUIRK: the archive key is passwordRulesDescriptor")
    } else {
        check(false, "password rules archive")
    }

    let options = UITextSearchOptions()
    check(options.wordMatchMethod == .contains && options.stringCompareOptions.isEmpty, "QUIRK: bare search options match anywhere, with no compare options")
    check(UITextPlaceholder().rects.isEmpty, "a bare placeholder has no rectangles")
    check(UIDictationPhrase().alternativeInterpretations == nil, "a bare phrase has no alternatives")
    // Observed on Mac Catalyst 27.0: the strings the SDK calls non-null are nil on bare objects; read
    // through key-value coding, as Swift would trust the non-null type.
    check(UIDictationPhrase().value(forKey: "text") == nil, "QUIRK: a bare phrase has no text")
    // The two instance variables the SDK's header declares, by the names and types the header gives them.
    let phraseVariables = ["_text", "_alternativeInterpretations"].map { (name: String) -> String? in
        class_getInstanceVariable(UIDictationPhrase.self, name).flatMap { ivar_getTypeEncoding($0) }.map { String(cString: $0) }
    }
    check(phraseVariables.allSatisfy { $0?.hasPrefix("@") == true }, "a phrase has the header's two instance variables: \(phraseVariables)")
    check(UILexicon().entries.isEmpty, "QUIRK: a bare lexicon has no entries")
    let entry = UILexiconEntry()
    check((entry.copy() as AnyObject) !== entry, "QUIRK: a copy of a lexicon entry is a new object")
    check(entry.value(forKey: "documentText") == nil && entry.value(forKey: "userInput") == nil, "QUIRK: a bare entry has no strings")

    // The conversation classes are not available to Mac Catalyst code, so they are reached through the runtime.
    if let type = NSClassFromString("UIMailConversationContext") as? NSObject.Type {
        let made = type.init()
        check(made.value(forKey: "threadIdentifier") == nil && made.value(forKey: "responseSubject") == nil, "QUIRK: a conversation context's values are nil at first")
        check((made.value(forKey: "responseHasCustomSignature") as? Bool) == false, "no custom signature at first")
        made.setValue("t1", forKey: "threadIdentifier")
        check(made.value(forKey: "threadIdentifier") as? String == "t1", "a context keeps its thread")
    } else {
        check(false, "UIMailConversationContext exists")
    }
    if let type = NSClassFromString("UIMessageConversationEntry") as? NSObject.Type {
        let made = type.init()
        let text = NSMutableString(string: "abc")
        made.setValue(text, forKey: "text")
        text.append("d")
        check(made.value(forKey: "text") as? String == "abc", "an entry copies its text")
        check((made.value(forKey: "dataKind") as? Int) == 0 && (made.value(forKey: "wasSentBySelf") as? Bool) == false, "a message entry is text, not sent by self")
    } else {
        check(false, "UIMessageConversationEntry exists")
    }
    check(NSClassFromString("UISmartReplySuggestion")?.superclass() == NSClassFromString("UIInputSuggestion"), "a reply suggestion is an input suggestion")
    if let type = NSClassFromString("UISmartReplySuggestion") as? NSObject.Type {
        check(type.init().value(forKey: "smartReply") == nil, "QUIRK: a reply suggestion a program makes has no text")
    }
    // Declared nonnull, and nil all the same in an object just made.
    for (name, keys) in [
        ("UIConversationContext", ["entries", "selfIdentifiers", "responsePrimaryRecipientIdentifiers", "participantNameByIdentifier"]),
        ("UIConversationEntry", ["text", "senderIdentifier", "sentDate", "entryIdentifier", "replyThreadIdentifier", "primaryRecipientIdentifiers"]),
        ("UIMailConversationEntry", ["responseSecondaryRecipientIdentifiers"]),
    ] {
        guard let type = NSClassFromString(name) as? NSObject.Type else { check(false, "\(name) exists"); continue }
        let made = type.init()
        check(keys.allSatisfy { made.value(forKey: $0) == nil }, "QUIRK: the values of a bare \(name) are nil")
    }
    if let type = NSClassFromString("UIMailConversationEntry") as? NSObject.Type {
        let made = type.init()
        let names = NSMutableSet(object: "a")
        made.setValue(names, forKey: "primaryRecipientIdentifiers")
        names.add("b")
        check((made.value(forKey: "primaryRecipientIdentifiers") as? Set<String>) == ["a"], "an entry copies its recipients")
        check((made.value(forKey: "kind") as? Int) == 0, "a mail entry is of no kind at first")
    }
}

private let editSelectors = ["cut:", "copy:", "paste:", "select:", "selectAll:", "delete:"]

private func performable(_ responder: UIResponder) -> [String] {
    editSelectors.filter { responder.canPerformAction(Selector($0), withSender: nil) }
}

private func runTextEditActionTests() {
    check(performable(UIResponder()).isEmpty && performable(UIView()).isEmpty && performable(UILabel()).isEmpty, "a plain responder offers no editing actions")

    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
    check(performable(field).isEmpty, "an empty field offers nothing")
    field.text = "hello world"
    check(performable(field).isEmpty, "a field with a caret offers nothing while not editing")
    field.selectedTextRange = field.textRange(from: field.beginningOfDocument, to: field.position(from: field.beginningOfDocument, offset: 5)!)
    check(performable(field) == ["copy:"], "QUIRK: a field that is not edited offers copy of a selection")
    field.isSecureTextEntry = true
    check(performable(field).isEmpty, "a secure field offers no copy")
    field.isSecureTextEntry = false
    field.selectedTextRange = field.textRange(from: field.beginningOfDocument, to: field.position(from: field.beginningOfDocument, offset: 5)!)
    field.selectAll(nil)
    check(field.offset(from: field.selectedTextRange!.start, to: field.selectedTextRange!.end) == 5, "QUIRK: select all does nothing while the field is not edited")

    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    check(performable(view).isEmpty, "an empty text view offers nothing")
    view.text = "hello world"
    view.selectedRange = NSRange(location: 0, length: 5)
    check(performable(view) == ["copy:"], "QUIRK: a text view that is not the first responder offers copy of a selection")
    view.isEditable = false
    check(performable(view) == ["copy:"], "a read-only text view offers copy")
    view.isEditable = true
    view.selectAll(nil)
    check(view.selectedRange == NSRange(location: 0, length: 11), "QUIRK: select all works on a text view that is not the first responder")
    view.selectedRange = NSRange(location: 2, length: 0)
    view.select(nil)
    check(view.selectedRange == NSRange(location: 0, length: 5), "QUIRK: select picks the word at the caret")

    check(view.pasteConfiguration == nil && field.pasteConfiguration == nil, "no paste configuration at first")
    check(view.dataDetectorTypes == [] && !view.isFindInteractionEnabled && view.findInteraction == nil, "no data detectors and no find interaction at first")
}

private final class EditMenuDelegate: NSObject, UIEditMenuInteractionDelegate {
    var log: [String] = []
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration, suggestedActions: [UIMenuElement]) -> UIMenu? {
        log.append("menu")
        return nil
    }
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willPresentMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) {
        log.append("present")
    }
}

private func runEditMenuTests() {
    let configuration = UIEditMenuConfiguration(identifier: nil, sourcePoint: CGPoint(x: 3, y: 4))
    check(configuration.sourcePoint == CGPoint(x: 3, y: 4) && configuration.preferredArrowDirection == .automatic, "a configuration keeps its point and points automatically")
    check(UUID(uuidString: "\(configuration.identifier)") != nil, "QUIRK: a nil identifier becomes a UUID string")
    let named = UIEditMenuConfiguration(identifier: "x" as NSString, sourcePoint: .zero)
    check("\(named.identifier)" == "x" && !configuration.isEqual(named), "a given identifier is kept")
    check(configuration.description.contains("arrowDirection=.automatic") && configuration.description.contains("sourcePoint={3, 4}"), "QUIRK: the description names the point and arrow")

    let delegate = EditMenuDelegate()
    let interaction = UIEditMenuInteraction(delegate: delegate)
    let far = CGPoint(x: CGFloat.greatestFiniteMagnitude, y: CGFloat.greatestFiniteMagnitude)
    check(interaction.location(in: nil) == far && interaction.view == nil, "QUIRK: no menu shown is the largest location")
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    view.addInteraction(interaction)
    check(interaction.view === view, "the interaction knows its view")
    interaction.presentEditMenu(with: configuration)
    interaction.reloadVisibleMenu()
    interaction.updateVisibleMenuPosition(animated: false)
    interaction.dismissMenu()
    check(delegate.log.isEmpty && interaction.location(in: view) == far, "QUIRK: a view outside a window shows no menu and asks nothing")

    let controller = UIMenuController.shared
    check(controller === UIMenuController.shared, "one shared menu controller")
    check(!controller.isMenuVisible && controller.arrowDirection == .default && controller.menuItems == nil && controller.menuFrame == .zero, "the controller starts hidden with no items")
    controller.isMenuVisible = true
    check(!controller.isMenuVisible, "QUIRK: the menu stays hidden with no target")
    let item = UIMenuItem(title: "T", action: #selector(NSObject.copy))
    check(item.title == "T" && item.action == #selector(NSObject.copy), "an item keeps its title and action")
    controller.menuItems = [item]
    check(controller.menuItems?.first === item, "the controller keeps its items")
    controller.menuItems = nil
}

private func runInputViewTests() {
    let keyboard = UIInputView(frame: CGRect(x: 0, y: 0, width: 320, height: 200), inputViewStyle: .keyboard)
    check(keyboard.inputViewStyle == .keyboard && !keyboard.allowsSelfSizing, "an input view keeps its style and does not size itself")
    keyboard.allowsSelfSizing = true
    check(keyboard.allowsSelfSizing, "an input view may size itself")
    check(UIInputView(frame: .zero).inputViewStyle == .default, "a plain input view has the default style")

    let controller = UIInputViewController()
    let inputView = controller.inputView
    check(inputView != nil && inputView?.inputViewStyle == .default && inputView?.frame == .zero, "QUIRK: the controller makes a plain input view")
    check(controller.view === inputView, "the input view is the controller's view")
    check(controller.primaryLanguage == nil && !controller.hasDictationKey, "no language and no dictation key at first")
    check(controller.hasFullAccess && controller.needsInputModeSwitchKey, "QUIRK: full access and a switch key outside a keyboard extension")
    controller.primaryLanguage = "fr-FR"
    controller.hasDictationKey = true
    check(controller.primaryLanguage == nil && controller.hasDictationKey, "QUIRK: the language stays unset outside an extension")

    let responder = UIResponder()
    check(responder.inputView == nil && responder.inputAccessoryView == nil, "a responder has no input views")
    check(responder.inputViewController == nil && responder.inputAccessoryViewController == nil, "a responder has no input view controllers")
    check(responder.textInputMode == nil && responder.textInputContextIdentifier == nil, "a responder that is not first has no input mode")
    check(responder.inputAssistantItem === responder.inputAssistantItem, "a responder keeps one assistant item")
    UIResponder.clearTextInputContextIdentifier("anything")

    let view = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
    let guide = view.keyboardLayoutGuide
    check(guide === view.keyboardLayoutGuide && guide.owningView === view, "QUIRK: one keyboard guide for each view, owned by it")
    check(guide.identifier == "UIViewKeyboardLayoutGuide" && view.layoutGuides.count == 1, "QUIRK: the guide is named and added to the view")
    check(!guide.followsUndockedKeyboard && !guide.usesBottomSafeArea && guide.keyboardDismissPadding == 0, "QUIRK: the guide's options start off")
    let other = UIView()
    view.addSubview(other)
    let near = other.bottomAnchor.constraint(equalTo: guide.topAnchor)
    let away = other.topAnchor.constraint(equalTo: guide.topAnchor)
    guide.setConstraints([near], activeWhenNearEdge: .bottom)
    guide.setConstraints([away], activeWhenAwayFrom: .top)
    check(!near.isActive && !away.isActive, "QUIRK: tracked constraints stay off outside a window")
    guide.removeAllTrackedConstraints()
    check(!near.isActive && !away.isActive, "removing tracked constraints leaves them off")
}

private func runSearchTextFieldTests() {
    let field = UISearchTextField(frame: CGRect(x: 0, y: 0, width: 300, height: 36))
    func offset(_ position: UITextPosition) -> Int { field.offset(from: field.beginningOfDocument, to: position) }
    check(field.tokens.isEmpty && field.allowsDeletingTokens && field.allowsCopyingTokens, "a search field starts with no tokens")
    check(field.searchSuggestions?.isEmpty == true && field.tokenBackgroundColor != nil, "QUIRK: no suggestions and a token color at first")
    check(field.borderStyle == .roundedRect && field.clearButtonMode == .whileEditing, "QUIRK: a rounded border and a clear button while editing")
    check(field.leftView != nil && field.leftViewMode == .always, "QUIRK: an icon on the left at all times")

    field.text = "hello"
    let one = UISearchToken(icon: nil, text: "One")
    let two = UISearchToken(icon: nil, text: "Two")
    check(one.representedObject == nil, "a token represents nothing at first")
    field.insertToken(one, at: 0)
    field.insertToken(two, at: 1)
    check(field.text == "hello" && field.attributedText?.length == 5, "QUIRK: the text leaves the tokens out")
    check(offset(field.endOfDocument) == 7 && field.tokens.count == 2 && field.tokens.first === one, "QUIRK: each token takes one place before the text")
    check(offset(field.textualRange.start) == 2 && offset(field.textualRange.end) == 7, "the text follows the tokens")
    check(offset(field.positionOfToken(at: 0)) == 0 && offset(field.positionOfToken(at: 1)) == 1, "a token stands at its index")
    let all = field.textRange(from: field.beginningOfDocument, to: field.endOfDocument)!
    check(field.tokens(in: all).count == 2 && field.tokens(in: field.textualRange).isEmpty, "a range takes in the tokens it covers")

    field.replaceTextualPortion(of: field.textualRange, with: UISearchToken(icon: nil, text: "Three"), at: 2)
    check(field.text == "" && field.tokens.count == 3 && offset(field.endOfDocument) == 3, "QUIRK: replacing the text with a token")
    field.removeToken(at: 0)
    check(field.tokens.count == 2 && field.tokens.first === two && offset(field.endOfDocument) == 2, "removing a token")
    field.tokens = []
    check(offset(field.endOfDocument) == 0, "clearing the tokens")

    let bar = UISearchBar()
    check(bar.searchTextField === bar.searchTextField, "a bar keeps one field")
    bar.text = "abc"
    check(bar.searchTextField.text == "abc", "QUIRK: the bar's text is the field's")
    bar.searchTextField.text = "xyz"
    check(bar.text == "xyz", "QUIRK: the field's text is the bar's")
    bar.placeholder = "Find"
    check(bar.searchTextField.placeholder == "Find", "the bar's placeholder is the field's")
    check(!bar.isLookToDictateEnabled, "looking does not start dictation")
}

private func runShadowAndAttachmentTests() {
    let shadow = NSShadow()
    check(shadow.shadowOffset == .zero && shadow.shadowBlurRadius == 0, "a shadow starts with no offset or blur")
    check(shadow.shadowColor != nil && shadow.description == "NSShadow {0, 0}", "QUIRK: a default color and a short description")
    shadow.shadowColor = UIColor.red
    shadow.shadowOffset = CGSize(width: 2, height: 3)
    shadow.shadowBlurRadius = 4
    let copied = shadow.copy() as! NSShadow
    check(copied !== shadow && copied.isEqual(shadow) && copied.hash == shadow.hash, "a copy is a new, equal shadow")
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: shadow, requiringSecureCoding: true),
       let read = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSShadow.self, from: data) {
        check(read.shadowOffset == CGSize(width: 2, height: 3) && read.shadowBlurRadius == 4 && read.isEqual(shadow), "a shadow survives archiving")
    } else {
        check(false, "a shadow archives")
    }

    let empty = NSTextAttachment()
    check(empty.contents == nil && empty.fileType == nil && empty.image == nil && empty.bounds == .zero, "an attachment starts empty")
    check(empty.fileWrapper == nil && empty.lineLayoutPadding == 0, "no file and no padding at first")
    check(empty.allowsTextAttachmentView && empty.usesTextAttachmentView, "QUIRK: an attachment allows and uses a view at first")
    let data = NSTextAttachment(data: Data("abc".utf8), ofType: "public.plain-text")
    check(data.contents == Data("abc".utf8) && data.fileType == "public.plain-text" && data.image == nil, "an attachment keeps its data and type")
    let image = UIImage()
    let pictured = NSTextAttachment(image: image)
    check(pictured.image === image && pictured.bounds == .zero && pictured.contents == nil, "a picture attachment keeps its picture")
    let string = NSAttributedString(attachment: pictured)
    check(string.length == 1 && string.string == "\u{FFFC}", "an attachment string is one attachment character")
    check(string.attribute(NSAttributedString.Key("NSAttachment"), at: 0, effectiveRange: nil) as? NSTextAttachment === pictured, "the character carries the attachment")
    check(string.containsAttachments(in: NSRange(location: 0, length: 1)) && !NSAttributedString(string: "x").containsAttachments(in: NSRange(location: 0, length: 1)), "finding attachments in a range")

    let location = NSTextContentStorage().documentRange.location
    let provider = NSTextAttachmentViewProvider(textAttachment: empty, parentView: nil, textLayoutManager: nil, location: location)
    check(provider.view == nil && !provider.tracksTextAttachmentViewBounds && provider.textAttachment === empty, "QUIRK: a provider has no view until one is made")
}

private final class SelectionDisplayDelegate: NSObject, UITextSelectionDisplayInteractionDelegate {}

private func runTextInteractionTests() {
    let textView = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    textView.text = "hello world"
    let interaction = UITextInteraction(for: .editable)
    check(interaction.textInteractionMode == .editable && UITextInteraction(for: .nonEditable).textInteractionMode == .nonEditable, "an interaction keeps its mode")
    check(interaction.textInput == nil && interaction.view == nil && interaction.gesturesForFailureRequirements.isEmpty, "a new interaction has no input, view or gestures")
    let host = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    host.addInteraction(interaction)
    check(interaction.view === host && interaction.gesturesForFailureRequirements.isEmpty, "QUIRK: adding an interaction without input adds no gestures")
    interaction.textInput = textView
    check(interaction.textInput === textView, "an interaction keeps its input")

    let delegate = SelectionDisplayDelegate()
    let display = UITextSelectionDisplayInteraction(textInput: textView, delegate: delegate)
    check(display.isActivated && display.handleViews.count == 2 && display.cursorView is UIStandardTextCursorView, "QUIRK: a display starts active with a standard cursor and two handles")
    check(display.textInput === textView && display.delegate === delegate && display.view == nil, "a display keeps its input and delegate")
    check(display.cursorView.isBlinking, "QUIRK: the display's cursor blinks")
    display.isActivated = false
    check(!display.isActivated, "a display can be turned off")

    let cursor = UIStandardTextCursorView(frame: .zero)
    check(!cursor.isBlinking, "QUIRK: a new cursor view does not blink")
    cursor.isBlinking = true
    check(cursor.isBlinking, "a cursor view can blink")
    let animator: UITextCursorDropPositionAnimator = UITextCursorDropPositionAnimator(textCursorView: cursor, textInput: textView)
    check(animator.cursorView === cursor && animator.textInput === textView, "an animator keeps its cursor and input")
    var ran = 0
    animator.animate(alongsideChanges: { ran += 1 }, completion: { ran += 10 })
    animator.setCursorVisible(false, animated: false)
    check(ran == 0 && !cursor.isHidden, "QUIRK: outside a window the animator does nothing")
    check(!UITextFormattingCoordinator.isFontPanelVisible, "no font panel shows")
}

// Earlier tests can load the system's text frameworks into this process, and
// their categories on the Foundation string classes then win over this UIKit's,
// so its methods are put back in front of them. Against the system's UIKit
// nothing changes.
private func preferUIKitTextCategories() {
    var info = Dl_info()
    let layout = class_getMethodImplementation(UIView.self, #selector(UIView.layoutSubviews))
    guard dladdr(unsafeBitCast(layout, to: UnsafeRawPointer.self), &info) != 0 else { return }
    let uikitImage = info.dli_fbase
    let owners: [AnyClass] = [NSString.self, NSAttributedString.self, NSMutableAttributedString.self]
    for owner in owners + owners.compactMap({ object_getClass($0) }) {
        var count: UInt32 = 0
        guard let methods = class_copyMethodList(owner, &count) else { continue }
        defer { free(methods) }
        for index in 0..<Int(count) {
            let imp = method_getImplementation(methods[index])
            guard dladdr(unsafeBitCast(imp, to: UnsafeRawPointer.self), &info) != 0, info.dli_fbase == uikitImage,
                  let winner = class_getInstanceMethod(owner, method_getName(methods[index])),
                  method_getImplementation(winner) != imp else { continue }
            method_setImplementation(winner, imp)
        }
    }
}

// The font-taking NSString methods are unavailable in Swift, so they are
// called through their implementations.
private func fontSize(_ string: String, _ selector: String, _ font: UIFont?) -> CGSize {
    let sel = NSSelectorFromString(selector)
    typealias Call = @convention(c) (NSString, Selector, UIFont?) -> CGSize
    return unsafeBitCast(NSString.instanceMethod(for: sel), to: Call.self)(string as NSString, sel, font)
}

private func fontSize(_ string: String, constrainedTo size: CGSize, _ font: UIFont) -> CGSize {
    let sel = NSSelectorFromString("sizeWithFont:constrainedToSize:")
    typealias Call = @convention(c) (NSString, Selector, UIFont, CGSize) -> CGSize
    return unsafeBitCast(NSString.instanceMethod(for: sel), to: Call.self)(string as NSString, sel, font, size)
}

private func shrunkSize(_ string: String, _ font: UIFont, min: CGFloat, width: CGFloat) -> (CGSize, CGFloat) {
    let sel = NSSelectorFromString("sizeWithFont:minFontSize:actualFontSize:forWidth:lineBreakMode:")
    typealias Call = @convention(c) (NSString, Selector, UIFont, CGFloat, UnsafeMutablePointer<CGFloat>?, CGFloat, NSLineBreakMode) -> CGSize
    var actual: CGFloat = 0
    let size = unsafeBitCast(NSString.instanceMethod(for: sel), to: Call.self)(string as NSString, sel, font, min, &actual, width, .byTruncatingTail)
    return (size, actual)
}

private func runFontDrawingTests() {
    let font = UIFont.systemFont(ofSize: 17)
    let text = "hello world, this is long text"
    let byAttributes = (text as NSString).size(withAttributes: [.font: font])
    let one = fontSize(text, "sizeWithFont:", font)
    // QUIRK: the width of one line is rounded up and its height is not; observed on Mac Catalyst 27.0.
    check(one.width == byAttributes.width.rounded(.up) && one.height == byAttributes.height, "one line measured with a font")
    check(fontSize(text, "sizeWithFont:", nil) == .zero, "no font, no size")
    check(fontSize("", "sizeWithFont:", font).width == 0 && fontSize("", "sizeWithFont:", font).height > 0, "an empty string is one empty line")
    let wrapped = fontSize(text, constrainedTo: CGSize(width: 100, height: 1000), font)
    check(wrapped.width <= 100 && wrapped.height > one.height * 2, "text wraps inside a size")
    let (small, actual) = shrunkSize(text, font, min: 8, width: 100)
    check(actual == 8 && small.width <= 100, "the font shrinks no further than the smallest size")
    let (_, larger) = shrunkSize(text, font, min: 14, width: 100)
    check(larger == 14, "a larger smallest size stops the shrinking sooner")

    UIGraphicsBeginImageContextWithOptions(CGSize(width: 300, height: 300), false, 1)
    let sel = NSSelectorFromString("drawAtPoint:withFont:")
    typealias Draw = @convention(c) (NSString, Selector, CGPoint, UIFont) -> CGSize
    let drawn = unsafeBitCast(NSString.instanceMethod(for: sel), to: Draw.self)(text as NSString, sel, .zero, font)
    UIGraphicsEndImageContext()
    check(drawn.width == byAttributes.width && drawn.height == byAttributes.height, "drawing at a point returns the size drawn")
}

private func runTextItemAndWritingToolsTests() {
    if #available(iOS 18.2, macCatalyst 18.2, *) {
        let string = NSAttributedString(string: "Hello there")
        let context = UIWritingToolsCoordinator.Context(attributedString: string, range: NSRange(location: 1, length: 3))
        check(context.attributedString.string == "Hello there" && context.range == NSRange(location: 1, length: 3), "a context keeps its text and range")
        check(context.resolvedRange.location == NSNotFound && context.resolvedRange.length == 0, "nothing is resolved without Writing Tools")
        let other = UIWritingToolsCoordinator.Context(attributedString: string, range: NSRange(location: 0, length: 0))
        check(context.identifier != other.identifier, "each context has its own identifier")
        let textView = UITextView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
        let coordinator = textView.writingToolsCoordinator
        check(coordinator === textView.writingToolsCoordinator && coordinator.view === textView, "QUIRK: a text view keeps one coordinator, with itself as its view")
        check(textView.interactions.contains { $0 === coordinator }, "QUIRK: the coordinator is one of the text view's interactions")
        let plain = UITextView(frame: .zero)
        plain.writingToolsBehavior = .none
        check(plain.writingToolsCoordinator.view === plain, "QUIRK: a text view with no writing tools has a coordinator too")
    }

    // The menu is made by its factory method, which both UIKits have.
    typealias MenuFactory = @convention(c) (AnyClass, Selector, NSString, NSArray) -> UIMenu
    let menuSelector = NSSelectorFromString("menuWithTitle:children:")
    let factory = unsafeBitCast(method_getImplementation(class_getClassMethod(UIMenu.self, menuSelector)!), to: MenuFactory.self)
    let menu = factory(UIMenu.self, menuSelector, "Link", [] as NSArray)
    let configuration = UITextItem.MenuConfiguration(menu: menu)
    check(NSStringFromClass(type(of: configuration)) == "UITextItemMenuConfiguration", "a text item menu configuration is made")

    let fixed = NSMutableAttributedString(string: "a\u{FFFC}b")
    fixed.addAttribute(NSAttributedString.Key("NSAttachment"), value: NSTextAttachment(), range: NSRange(location: 0, length: 3))
    fixed.fixAttributes(in: NSRange(location: 0, length: 3))
    check(fixed.attribute(NSAttributedString.Key("NSAttachment"), at: 0, effectiveRange: nil) == nil, "fixing takes the attachment off an ordinary character")
    let plain = NSMutableAttributedString(string: "plain")
    plain.fixAttributes(in: NSRange(location: 0, length: 5))
    let fallback = plain.attribute(.font, at: 0, effectiveRange: nil) as? UIFont
    check(fallback?.pointSize == 12, "text without a font gets the default font")
}

private func runAttributedDocumentTests() {
    let text = NSAttributedString(string: "h\u{E9}llo\nworld")
    let plain: [NSAttributedString.DocumentAttributeKey: Any] = [.documentType: NSAttributedString.DocumentType.plain]
    let written = try? text.data(from: NSRange(location: 0, length: 5), documentAttributes: plain)
    // QUIRK: plain text is written in Mac OS Roman unless an encoding is given; observed on Mac Catalyst 27.0.
    check(written == Data([0x68, 0x8E, 0x6C, 0x6C, 0x6F]), "plain text is written in Mac OS Roman")
    var failed: Error?
    do { _ = try text.data(from: NSRange(location: 0, length: 5), documentAttributes: [:]) } catch { failed = error }
    check((failed as NSError?)?.code == 66062, "writing needs a document type")

    var attributes: NSDictionary?
    let read = try? NSAttributedString(data: Data("abc".utf8), options: [.documentType: NSAttributedString.DocumentType.plain], documentAttributes: &attributes)
    check(read?.string == "abc", "plain text is read")
    check((attributes?["CharacterEncoding"] as? Int) == 4 && (attributes?["DocumentType"] as? String) == "NSPlainText", "reading reports the encoding and type")
    check((read?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.pointSize == 12, "read text gets the default font")
    let roman = try? NSAttributedString(data: Data([0xE9, 0x74, 0xE9]), options: [.documentType: NSAttributedString.DocumentType.plain], documentAttributes: &attributes)
    check(roman?.string == "\u{C8}t\u{C8}" && (attributes?["CharacterEncoding"] as? Int) == 30, "text that is not UTF-8 reads as Mac OS Roman")
    let mutable = NSMutableAttributedString(string: "old")
    check((try? mutable.read(from: Data("new".utf8), options: [.documentType: NSAttributedString.DocumentType.plain], documentAttributes: nil)) != nil && mutable.string == "new", "reading replaces a mutable string's text")
    var missing: Error?
    do { _ = try NSAttributedString(url: URL(fileURLWithPath: "/nonexistent/x.txt"), options: [:], documentAttributes: nil) } catch { missing = error }
    check((missing as NSError?)?.code == 260, "a missing file fails as the file does")

    check(NSAttributedString.readableTypeIdentifiersForItemProvider.contains("public.utf8-plain-text"), "plain text is readable from item providers")
    check(text.writableTypeIdentifiersForItemProvider.first == "com.apple.uikit.attributedstring", "the archived string comes first for item providers")
    check(!text.prefersRTFD(in: NSRange(location: 0, length: text.length)), "text without attachments does not prefer RTFD")
    let fromProvider = try? NSAttributedString.object(withItemProviderData: Data("xyz".utf8), typeIdentifier: "public.utf8-plain-text")
    check(fromProvider?.string == "xyz", "item provider text is read")
    var loaded: Data?
    _ = text.loadData(withTypeIdentifier: "public.utf8-plain-text", forItemProviderCompletionHandler: { (data: Data?, _: Error?) in loaded = data })
    let deadline = Date(timeIntervalSinceNow: 2)
    while loaded == nil && Date() < deadline { RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05)) }
    check(loaded == Data("h\u{E9}llo\nworld".utf8), "text is handed to item providers as UTF-8")

    // QUIRK: no content that could be written makes an adaptive image glyph: not a PNG image, and not HEIC data of
    // one picture or of several; observed on Mac Catalyst 27.0.
    let glyphClass: AnyClass? = NSClassFromString("NSAdaptiveImageGlyph")
    let png = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { _ in UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 4)) }.pngData() ?? Data()
    var contents = [("a PNG image", png)]
    for sizes in [[2], [8, 16, 32]] {
        // HEIC is written where the machine has an encoder for it.
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, "public.heic" as CFString, sizes.count, nil) else { continue }
        for size in sizes {
            let picture = UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { _ in UIRectFill(CGRect(x: 0, y: 0, width: size, height: size)) }
            if let image = picture.cgImage { CGImageDestinationAddImage(destination, image, nil) }
        }
        if CGImageDestinationFinalize(destination) { contents.append(("HEIC data of \(sizes.count)", data as Data)) }
    }
    for (name, content) in contents {
        let made = (glyphClass as? NSObject.Type).map { type -> AnyObject? in
            let sel = NSSelectorFromString("initWithImageContent:")
            typealias Make = @convention(c) (AnyObject, Selector, NSData) -> AnyObject?
            let instance = type.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
            return unsafeBitCast(type.instanceMethod(for: sel), to: Make.self)(instance, sel, content as NSData)
        }
        check(made.flatMap { $0 } == nil, "\(name) makes no glyph")
    }
}

private func runDragPreviewRendererTests() {
    // The layout manager holds its text storage weakly, so the storages are kept here.
    var storages: [NSTextStorage] = []
    func renderer(_ text: String, _ range: NSRange, width: CGFloat, unify: Bool = false) -> UITextDragPreviewRenderer {
        let storage = NSTextStorage(string: text, attributes: [.font: UIFont.systemFont(ofSize: 12)])
        storages.append(storage)
        let layout = NSLayoutManager()
        storage.addLayoutManager(layout)
        layout.addTextContainer(NSTextContainer(size: CGSize(width: width, height: 1000)))
        return UITextDragPreviewRenderer(layoutManager: layout, range: range, unifyRects: unify)
    }
    let one = renderer("Hello", NSRange(location: 0, length: 5), width: 300)
    check(one.firstLineRect == .zero && one.lastLineRect == .zero && one.bodyRect.origin == .zero && one.bodyRect.width > 0, "one line is all body")
    check(one.image.size.width >= one.bodyRect.width && one.image.size.width - one.bodyRect.width < 1, "the picture fits the text")
    let long = "one two three four five six seven eight nine ten"
    let many = renderer(long, NSRange(location: 2, length: 40), width: 60)
    check(many.firstLineRect.minY == 0 && many.firstLineRect.minX > 0, "the first line starts where the range does")
    check(many.bodyRect.minX == 0 && many.bodyRect.minY == many.firstLineRect.maxY && many.lastLineRect.minY == many.bodyRect.maxY, "the middle lines sit between the first and the last")
    check(many.lastLineRect.minX == 0 && abs(many.image.size.height - many.lastLineRect.maxY) < 1, "the last line ends the picture")
    let unified = renderer(long, NSRange(location: 2, length: 40), width: 60, unify: true)
    // QUIRK: unified rectangles reach one point into the middle lines; observed on Mac Catalyst 27.0.
    check(unified.firstLineRect.height == many.firstLineRect.height + 1 && unified.lastLineRect.minY == many.lastLineRect.minY - 1, "unified rectangles overlap the middle")
    let two = renderer("one two three four five six", NSRange(location: 2, length: 12), width: 60)
    check(two.bodyRect == .zero && two.firstLineRect.height > 0 && two.lastLineRect.height > 0, "two lines have no middle")
    let none = renderer("Hello", NSRange(location: 0, length: 0), width: 300)
    check(none.bodyRect == .zero && none.image.size == .zero, "an empty range draws nothing")
    var first = many.firstLineRect, body = many.bodyRect, last = many.lastLineRect
    many.adjust(firstLineRect: &first, bodyRect: &body, lastLineRect: &last, textOrigin: CGPoint(x: 10, y: 20))
    check(first == many.firstLineRect && body == many.bodyRect && last == many.lastLineRect, "adjusting leaves the rectangles as they are")
    check(storages.count == 5, "every text storage was kept")
}
