import CoreText
import Foundation
import UIKit

// The text area's Swift overlay and C functions. Every expectation was recorded from the system's UIKit
// on Mac Catalyst 27.0, and this file passes against it as well as ours. UITextFormattingViewController
// is unavailable on Mac Catalyst, so its delegate cannot be observed or tested here.

@_silgen_name("UIWritingToolsCoordinatorTextAnimationDebugDescription")
private func textAnimationDescription(_ animation: Int) -> Unmanaged<NSString>
@_silgen_name("NSTextAlignmentToCTTextAlignment")
private func textAlignmentToCoreText(_ alignment: Int) -> UInt8
@_silgen_name("NSTextAlignmentFromCTTextAlignment")
private func textAlignmentFromCoreText(_ alignment: UInt8) -> Int

/// A codable wrapper that encodes an attributed string with UIKit's scope.
private struct ScopedText: Codable {
    @CodableConfiguration(from: AttributeScopes.UIKitAttributes.self) var text = AttributedString()
}

private final class ScribbleElements: NSObject, UIIndirectScribbleInteractionDelegate {
    var asked: CGRect?
    func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CGRect, completion: @escaping ([String]) -> Void) {
        asked = rect
        completion(["a", "b"])
    }
    func indirectScribbleInteraction(_ interaction: any UIInteraction, isElementFocused elementIdentifier: String) -> Bool { false }
    func indirectScribbleInteraction(_ interaction: any UIInteraction, frameForElement elementIdentifier: String) -> CGRect { .zero }
    func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: String, referencePoint focusReferencePoint: CGPoint, completion: @escaping ((any UIResponder & UITextInput)?) -> Void) { completion(nil) }
}

func runTextOverlayTests() {
    // On the iOS ABI Core Text numbers center and right the other way round; Intel Mac Catalyst uses Core
    // Text's numbers. Other values pass through. The functions are called by their C names to reach numbers
    // no case has; Swift's own names for them are the two initializers below.
    #if arch(x86_64)
    check([0, 1, 2, 3, 4, 6].map { textAlignmentToCoreText($0) } == [0, 1, 2, 3, 4, 6], "each alignment has its Core Text alignment")
    check([0, 1, 2, 3, 4, 255].map { textAlignmentFromCoreText($0) } == [0, 1, 2, 3, 4, 255], "each Core Text alignment has its alignment")
    #else
    check([0, 1, 2, 3, 4, 6].map { textAlignmentToCoreText($0) } == [0, 2, 1, 3, 4, 6], "each alignment has its Core Text alignment")
    check([0, 1, 2, 3, 4, 255].map { textAlignmentFromCoreText($0) } == [0, 2, 1, 3, 4, 255], "each Core Text alignment has its alignment")
    #endif
    check(textAlignmentToCoreText(-1) == 255, "an alignment is cut to a byte")
    check(NSTextAlignment(CTTextAlignment.right) == .right && NSTextAlignment(CTTextAlignment.center) == .center, "Swift's initializer from Core Text")
    let pairs: [(NSTextAlignment, CTTextAlignment)] = [(.left, .left), (.center, .center), (.right, .right), (.justified, .justified), (.natural, .natural)]
    check(pairs.allSatisfy { CTTextAlignment($0.0) == $0.1 && NSTextAlignment($0.1) == $0.0 }, "Swift's initializer to Core Text keeps each name")
    check(pairs.allSatisfy { CTTextAlignment($0.0).rawValue == textAlignmentToCoreText($0.0.rawValue) }, "and is the C function")

    let names = [0, 1, 2, 3, 10, -1].map { textAnimationDescription($0).takeUnretainedValue() as String }
    check(names == ["Awaiting-new-text animation", "Text removal animation", "Text insertion animation",
                    "Unknown text animation", "Unknown text animation", "Unknown text animation"], "text animation names: \(names)")

    check(UITextDirection.storage(.forward).rawValue == 0 && UITextDirection.storage(.backward).rawValue == 1, "storage directions")
    check(UITextDirection.layout(.right).rawValue == 2 && UITextDirection.layout(.left).rawValue == 3
        && UITextDirection.layout(.up).rawValue == 4 && UITextDirection.layout(.down).rawValue == 5, "layout directions")

    // Camera capture: every responder answers the message; a plain responder does not offer it.
    let capture = NSSelectorFromString("captureTextFromCamera:")
    let responder = UIResponder()
    check(responder.responds(to: capture), "a responder answers captureTextFromCamera:")
    check(!responder.canPerformAction(capture, withSender: nil), "a plain responder does not offer it")
    responder.captureTextFromCamera(nil)

    let command = UIKeyCommand(title: "T", image: nil, action: #selector(UIResponder.copy(_:)), input: "c", modifierFlags: [.command],
                               propertyList: "p", alternates: [], discoverabilityTitle: "D", attributes: [.destructive], state: .on)
    check(command.title == "T" && command.input == "c" && command.modifierFlags == .command, "a key command's title and keys")
    check(command.propertyList as? String == "p" && command.discoverabilityTitle == "D", "its property list and discoverability title")
    check(command.attributes == .destructive && command.state == .on && command.action == #selector(UIResponder.copy(_:)), "its attributes, state and action")
    let plain = UIKeyCommand(action: #selector(UIResponder.copy(_:)), input: "x")
    check(plain.title == "" && plain.image == nil && plain.discoverabilityTitle == nil && plain.propertyList == nil, "a key command's defaults")
    check(plain.modifierFlags == [] && plain.attributes == [] && plain.state == .off && !plain.wantsPriorityOverSystemBehavior, "and its flags")
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        let titled = UIKeyCommand(title: "T", subtitle: "S", action: #selector(UIResponder.copy(_:)), input: "c")
        check(titled.subtitle == "S" && titled.preferredImageVisibility == .automatic, "a key command's subtitle")
    }

    let edit = UIEditMenuConfiguration(identifier: nil, sourcePoint: CGPoint(x: 1, y: 2))
    check(UUID(uuidString: "\(edit.identifier)") != nil && edit.sourcePoint == CGPoint(x: 1, y: 2), "an edit menu without an identifier gets one")
    check(UIEditMenuConfiguration(identifier: "x", sourcePoint: .zero).identifier == AnyHashable("x"), "or keeps the one given")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let view = UITextView()
        view.text = "Hello world, again"
        check(view.selectedRanges == [NSRange(location: 18, length: 0)], "a text view's selection starts at the end")
        view.selectedRanges = [NSRange(location: 1, length: 2), NSRange(location: 6, length: 3)]
        check(view.selectedRanges == [NSRange(location: 1, length: 2), NSRange(location: 6, length: 3)], "ranges are kept")
        check(view.selectedRange == NSRange(location: 1, length: 8), "the selection is their union")
        view.selectedRanges = []
        check(view.selectedRanges == [NSRange(location: 9, length: 0)], "no ranges leave an insertion point at the end")
        view.selectedRange = NSRange(location: 4, length: 0)
        check(view.selectedRanges == [NSRange(location: 4, length: 0)], "a new selection replaces the ranges")
        view.selectedRanges = [NSRange(location: 6, length: 3), NSRange(location: 1, length: 2)]
        check(view.selectedRanges.first == NSRange(location: 6, length: 3), "ranges keep the order given")
        view.selectedRanges = [NSRange(location: 100, length: 5)]
        check(view.selectedRanges == [NSRange(location: 18, length: 0)], "a range past the text is cut to it")
    }

    let scribble = ScribbleElements()
    let interaction = UIIndirectScribbleInteraction(delegate: scribble)
    check(interaction.delegate === scribble && interaction.view == nil && !interaction.isHandlingWriting, "a new indirect scribble interaction")
    check(!interaction.isKind(of: NSClassFromString("UIIndirectScribbleInteraction")!), "it is not the Objective-C interaction")
    check(!scribble.indirectScribbleInteraction(interaction, shouldDelayFocusForElement: "a"), "focus is not delayed by default")
    let host = UIView()
    host.addInteraction(interaction)
    check(interaction.view === host, "an added interaction knows its view")
    host.removeInteraction(interaction)
    check(interaction.view == nil, "and forgets it when removed")
    interaction.willMove(to: host)
    check(interaction.view == nil, "its view is set only once it has moved")

    // UIKit's attribute scope in archives: plain values are written as JSON values under the keys' names.
    var container = AttributeContainer()
    container.uiKit.kern = 2
    container.uiKit.underlineStyle = .double
    container.uiKit.textEffect = .letterpressStyle
    container.uiKit.strokeWidth = 1.5
    container.uiKit.tracking = 3
    container.uiKit.textItemTag = "t"
    container.uiKit.baselineOffset = 1
    container.uiKit.ligature = 1
    var scoped = ScopedText()
    scoped.text = AttributedString("A", attributes: container)
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let json = (try? encoder.encode(scoped)).map { String(decoding: $0, as: UTF8.self) }
    check(json == #"{"text":["A",{"CTTracking":3,"NSBaselineOffset":1,"NSKern":2,"NSLigature":1,"NSStrokeWidth":1.5,"NSTextEffect":"_UIKitNewLetterpressStyle","NSUnderline":9,"UITextItemTagAttribute":"t"}]}"#, "scope JSON: \(json ?? "nil")")
    let decoded = try? JSONDecoder().decode(ScopedText.self, from: Data(#"{"text":["A",{"NSKern":4,"NSUnderline":9,"NSTextEffect":"_UIKitNewLetterpressStyle","CTTracking":1}]}"#.utf8))
    let run = decoded?.text.runs.first
    check(run?.uiKit.kern == 4 && run?.uiKit.underlineStyle == .double && run?.uiKit.textEffect == .letterpressStyle && run?.uiKit.tracking == 1, "scope JSON is read back")
    var objects = AttributeContainer()
    objects.uiKit.font = UIFont.systemFont(ofSize: 13)
    var withFont = ScopedText()
    withFont.text = AttributedString("A", attributes: objects)
    let fontJSON = try? encoder.encode(withFont)
    check(fontJSON.map { String(decoding: $0, as: UTF8.self).hasPrefix(#"{"text":["A",{"NSFont":"YnBsaXN0MDDU"#) } == true, "a font is written as a keyed archive")
    let fontBack = fontJSON.flatMap { try? JSONDecoder().decode(ScopedText.self, from: $0) }
    check(fontBack?.text.runs.first?.uiKit.font?.pointSize == 13, "and read back")

    // Foundation's conversions find UIKit's scope by themselves. Foundation looks the scope's type up in
    // the image at UIKitCore's install path (swift-foundation's _loadDefaultAttributes), so this holds only
    // where that image is loaded; a UIKit loaded from anywhere else is never found.
    if dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore", RTLD_NOLOAD) != nil {
        let string = NSAttributedString(string: "B", attributes: [.font: UIFont.systemFont(ofSize: 20), .kern: 3, .foregroundColor: UIColor.blue])
        let converted = AttributedString(string)
        check(converted.runs.first?.uiKit.font?.pointSize == 20 && converted.runs.first?.uiKit.kern == 3, "UIKit's attributes convert without naming the scope")
        let back = NSAttributedString(AttributedString("C", attributes: container))
        check(back.attribute(.kern, at: 0, effectiveRange: nil) as? CGFloat == 2, "and convert back")
    }

    check(AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute.name == "CTAdaptiveImageProvider" && !AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute.inheritedByAddedText, "the image glyph key")
    check(AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute.runBoundaries == .character("\u{FFFC}"), "its runs are bounded by the replacement character")
}
