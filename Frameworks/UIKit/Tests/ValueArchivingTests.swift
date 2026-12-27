import CoreGraphics
import Foundation
import UIKit

// Values that copy, compare and archive though the SDK's headers do not say so, and gesture recognizers. What each
// archive holds was read from archives the system's UIKit wrote on Mac Catalyst 27.0.

/// The object a secure archive of another reads back as.
private func securely<Kept: NSObject>(_ object: Kept, with others: [AnyClass] = []) -> Kept? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [Kept.self] + others, from: data) as? Kept
}

/// The keys of an object's archive that are the class's own.
private func keys(_ object: NSObject) -> Set<String> { Set(archived(object).keys).subtracting(["$class"]) }

@MainActor
func runValueArchivingTests() {
    // Images and their assets.
    let image = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { $0.fill(CGRect(x: 0, y: 0, width: 2, height: 2)) }
    check(image.conforms(to: NSCopying.self) && (image.copy() as AnyObject) === image, "an image is its own copy")
    let asset = UIImageAsset()
    asset.register(image, with: UITraitCollection(userInterfaceStyle: .dark))
    check(keys(asset).isSuperset(of: ["UIImageAssetName", "UIImageAssetHasRegisteredImages", "UIImageAssetRegisteredImages"]), "an asset's keys: \(keys(asset))")
    let readAsset = unarchived(asset) as? UIImageAsset
    check(readAsset !== asset && readAsset?.isEqual(asset) == true && readAsset?.hash == asset.hash, "an asset read back is equal")
    check(readAsset?.image(with: UITraitCollection(userInterfaceStyle: .dark)).size == CGSize(width: 2, height: 2), "and has its image")
    check(!asset.isEqual(UIImageAsset()), "two assets are not equal")
    check(unarchived(UIImageAsset()) is UIImageAsset, "an empty asset reads back")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        testCornerArchives()
        testSymbolTransitionArchives()
        let find = UIMenuSystem.FindElementGroupConfiguration()
        find.style = .editableText
        let findCopy = find.copy() as? UIMenuSystem.FindElementGroupConfiguration
        check(findCopy !== find && findCopy?.style == .editableText, "a menu's find group copies with its style")
    }

    // Dictated phrases.
    let phrase = madeWithNothing(UIDictationPhrase.self)
    check(phrase.description == "UIDictationPhrase ... text: ((null)), alternativeInterpretations: ()", "a phrase with nothing: \(phrase)")
    check(phrase.isEqual(madeWithNothing(UIDictationPhrase.self)) && keys(phrase).isEmpty, "phrases with nothing are equal, and archive nothing")
    phrase.setValue("tx", forKey: "text")
    phrase.setValue(["b", "c"], forKey: "alternativeInterpretations")
    check(keys(phrase) == ["Text", "AlternativeInterpretations"] && securely(phrase)?.isEqual(phrase) == true, "a phrase reads back equal")
    check(phrase.description == "UIDictationPhrase ... text: (tx), alternativeInterpretations: (b, c)", "a phrase's description: \(phrase)")

    // What a document browser and a font picker are given.
    let action = UIDocumentBrowserAction(identifier: "i", localizedTitle: "t", availability: [.menu, .navigationBar]) { _ in }
    action.supportedContentTypes = ["public.text"]
    let actionCopy = action.copy() as? UIDocumentBrowserAction
    check(actionCopy !== action && actionCopy?.identifier == "i" && actionCopy?.supportedContentTypes == ["public.text"], "a browser action copies")
    let readAction = unarchived(action) as? UIDocumentBrowserAction
    check(readAction?.identifier == "i" && readAction?.localizedTitle == "t" && readAction?.availability == [.menu, .navigationBar], "and archives")
    let fonts = UIFontPickerViewController.Configuration()
    fonts.includeFaces = true
    fonts.displayUsingSystemFont = true
    fonts.filteredTraits = [.traitBold, .traitItalic]
    fonts.filteredLanguagesPredicate = NSPredicate(value: true)
    let readFonts = securely(fonts)
    check(readFonts?.includeFaces == true && readFonts?.displayUsingSystemFont == true && readFonts?.filteredTraits == [.traitBold, .traitItalic]
            && readFonts?.filteredLanguagesPredicate == nil, "a font picker's configuration archives, but for its languages")

    // Scenes.
    let condition = ("UISceneDestructionCondition" as NSString)
    if let type = NSClassFromString(condition as String) as? NSObject.Type {
        let dismissal = type.init()
        check(archived(dismissal)["UISceneDestructionConditionKind"] as? Int == 0, "a new destruction condition is the person's dismissal")
        check((unarchived(dismissal) as? NSObject)?.isEqual(dismissal) == true, "and reads back equal")
    }
    let scene = UIWindowScene.ActivationAction(identifier: UIAction.Identifier("i"), alternate: nil) { _ in
        UIWindowScene.ActivationConfiguration(userActivity: NSUserActivity(activityType: "a.b"))
    }
    let sceneData = try? NSKeyedArchiver.archivedData(withRootObject: scene, requiringSecureCoding: false)
    check(sceneData != nil && raisesInChild {
        let reader = try? NSKeyedUnarchiver(forReadingFrom: sceneData!)
        reader?.requiresSecureCoding = false
        _ = reader?.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
    }, "a scene's activation action is written, and refuses to be read")

    // Updates, notifications and input modes.
    let update = madeWithNothing(UICollectionViewUpdateItem.self)
    let updateCopy = update.copy() as? UICollectionViewUpdateItem
    check(update.updateAction == .insert && updateCopy !== update && updateCopy?.isEqual(update) == true, "an update item is an insertion, and copies")
    testNotificationSettingsArchives()
    check(unarchived(madeWithNothing(UITextInputMode.self)) == nil, "an input mode with no language does not read back")
    if let mode = UITextInputMode.activeInputModes.first {
        let read = unarchived(mode) as? UITextInputMode
        check(read?.primaryLanguage == mode.primaryLanguage && read?.isEqual(mode) == true && read?.hash == mode.hash, "one with a language reads back equal")
    }
}

@available(iOS 26.0, macCatalyst 26.0, *)
private func testCornerArchives() {
    typealias Make = @convention(c) (AnyClass, Selector, CGFloat) -> NSObject
    func make(_ name: String, _ selector: String, _ length: CGFloat) -> NSObject {
        let type: AnyClass = NSClassFromString(name)!, called = NSSelectorFromString(selector)
        return unsafeBitCast(method_getImplementation(class_getClassMethod(type, called)!), to: Make.self)(type, called, length)
    }
    let fixed = make("UICornerRadius", "fixedRadius:", 3), concentric = make("UICornerRadius", "containerConcentricRadiusWithMinimum:", 2)
    check(archived(fixed)["fixedRadius"] as? Double == 3 && archived(concentric)["containerConcentricMinimumRadius"] as? Double == 2,
          "a corner radius is archived under its kind's key")
    check(securely(fixed)?.isEqual(fixed) == true && securely(concentric)?.isEqual(concentric) == true, "corner radii read back equal")
    let capsule = (NSClassFromString("UICornerConfiguration")! as AnyObject).perform(NSSelectorFromString("capsuleConfiguration"))!.takeUnretainedValue() as! NSObject
    check(keys(capsule) == ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius", "uniformCorners"], "a corner configuration's keys")
    check(securely(capsule)?.isEqual(capsule) == true, "a capsule reads back equal")
    typealias Corners = @convention(c) (AnyClass, Selector, NSObject, NSObject) -> NSObject
    let type: AnyClass = NSClassFromString("UICornerConfiguration")!, edges = NSSelectorFromString("configurationWithUniformTopRadius:uniformBottomRadius:")
    let mixed = unsafeBitCast(method_getImplementation(class_getClassMethod(type, edges)!), to: Corners.self)(type, edges, fixed, concentric)
    check(securely(mixed)?.isEqual(mixed) == true && securely(mixed)?.isEqual(capsule) == false, "one of several radii reads back equal")
}

@available(iOS 26.0, macCatalyst 26.0, *)
private func testSymbolTransitionArchives() {
    let transition = madeWithNothing(UISymbolContentTransition.self)
    check(transition.isEqual(madeWithNothing(UISymbolContentTransition.self)), "transitions with nothing are equal")
    check((unarchived(transition) as? UISymbolContentTransition)?.isEqual(transition) == true, "and read back so")
}

@available(iOS, deprecated: 10.0)
private func testNotificationSettingsArchives() {
    let action = UIMutableUserNotificationAction()
    action.identifier = "x"
    action.title = "X"
    let category = UIMutableUserNotificationCategory()
    category.identifier = "c"
    category.setActions([action], for: .default)
    let settings = UIUserNotificationSettings(types: [.badge, .alert], categories: [category])
    check(keys(settings) == ["kUserNotificationCategoriesKey", "kUserNotificationTypesKey"] && archived(settings)["kUserNotificationTypesKey"] as? Int == 5,
          "notification settings are archived under the system's keys")
    let copy = settings.copy() as? UIUserNotificationSettings
    check(copy !== settings && copy?.isEqual(settings) == true, "notification settings copy to equal ones")
    let read = unarchived(settings) as? UIUserNotificationSettings
    check(read?.types == settings.types && read?.categories?.first?.identifier == "c", "and read back")
    let empty = madeWithNothing(UIUserNotificationSettings.self)
    check(empty.categories == nil && empty.types == [], "new ones have no categories")
    check(empty.description.hasSuffix("; types: (none);>"), "and say so: \(empty)")
    let all = UIUserNotificationSettings(types: [.badge, .alert, .sound], categories: nil)
    check(all.description.hasSuffix("; types: (UIUserNotificationTypeAlert UIUserNotificationTypeBadge UIUserNotificationTypeSound);>"), "the types are named: \(all)")
}

/// A recognizer of a program's own, which is archived as its class is.
@objc(ArchivedTapForTests) private final class ArchivedTap: UITapGestureRecognizer {
    static nonisolated(unsafe) var made = 0
    override init(target: Any?, action: Selector?) {
        ArchivedTap.made += 1
        super.init(target: target, action: action)
        numberOfTapsRequired = 4
    }
}

/// An edge pan of a program's own that sets itself up in the initializer with a target alone, and has a value of its own.
private final class LeftEdgePan: UIScreenEdgePanGestureRecognizer {
    static nonisolated(unsafe) var made = 0
    let kept = 7
    override init(target: Any?, action: Selector?) {
        LeftEdgePan.made += 1
        super.init(target: target, action: action)
        edges = .left
    }
}

/// A pan of a program's own that adds an `init`, as Swift allows where `init` is not a designated initializer.
private final class NamedPan: UIPanGestureRecognizer {
    static nonisolated(unsafe) var made = 0
    let kept = 7
    convenience init() {
        self.init(target: nil, action: nil)
        NamedPan.made += 1
        name = "named"
    }
}

/// Makes a recognizer of a subclass, written as Objective-C code writes one, with `init`; answers it, and how often its
/// initializer with a target was called.
@MainActor
private func callsOfInit(_ type: UIGestureRecognizer.Type) -> (UIGestureRecognizer, Int) {
    typealias Body = @convention(c) (AnyObject, Selector, AnyObject?, Selector?) -> Unmanaged<AnyObject>
    let selector = #selector(UIGestureRecognizer.init(target:action:))
    let inherited = unsafeBitCast(class_getMethodImplementation(type, selector), to: Body.self)
    let subclass = objc_allocateClassPair(type, "Noted" + NSStringFromClass(type), 0) as! UIGestureRecognizer.Type
    var calls = 0
    let body: @convention(block) (Unmanaged<AnyObject>, AnyObject?) -> Unmanaged<AnyObject> = { object, target in
        calls += 1
        return inherited(object.takeUnretainedValue(), selector, target, nil)
    }
    class_addMethod(subclass, selector, imp_implementationWithBlock(body), "@@:@:")
    objc_registerClassPair(subclass)
    return (madeWithNothing(subclass), calls)
}

@MainActor
func runGestureArchivingTests() {
    let common: Set<String> = ["UIGestureRecognizer.allowedTouchTypes", "UIGestureRecognizer.requiresExclusiveTouchType"]
    let plain = UIGestureRecognizer(target: nil, action: nil)
    check(plain.conforms(to: NSSecureCoding.self) && !plain.conforms(to: NSCopying.self), "a recognizer archives, and does not copy")
    check(keys(plain) == common && archived(plain)["UIGestureRecognizer.allowedTouchTypes"] as? Int == 15, "a new recognizer's archive: \(archived(plain))")
    plain.isEnabled = false
    plain.cancelsTouchesInView = false
    plain.delaysTouchesBegan = true
    plain.delaysTouchesEnded = false
    plain.requiresExclusiveTouchType = false
    plain.allowedPressTypes = [5]
    plain.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.pencil.rawValue)]
    plain.name = "n"
    let read = securely(plain)
    check(read?.isEnabled == false && read?.cancelsTouchesInView == false && read?.delaysTouchesBegan == true && read?.delaysTouchesEnded == false,
          "a recognizer's switches read back")
    check(read?.requiresExclusiveTouchType == false && read?.allowedPressTypes == plain.allowedPressTypes && read?.allowedTouchTypes == plain.allowedTouchTypes,
          "and what touches and presses it takes")
    check(read?.name == nil, "but not its name")

    let tap = UITapGestureRecognizer(target: nil, action: nil)
    tap.numberOfTapsRequired = 3
    tap.numberOfTouchesRequired = 2
    tap.buttonMaskRequired = .secondary
    let readTap = securely(tap)
    check(readTap?.numberOfTapsRequired == 3 && readTap?.numberOfTouchesRequired == 2 && readTap?.buttonMaskRequired == .secondary, "a tap reads back")
    let names = String(decoding: (try? NSKeyedArchiver.archivedData(withRootObject: tap, requiringSecureCoding: true)) ?? Data(), as: UTF8.self)
    check(names.contains("UITapRecognizer.numberOfTapsRequired") && !names.contains("UIKitTapCount"), "under the system's names")

    let press = UILongPressGestureRecognizer(target: nil, action: nil)
    check(keys(press) == common.union(["UILongPressGestureRecognizer._imp"]), "a new long press's archive")
    press.minimumPressDuration = 2
    press.allowableMovement = 4
    press.numberOfTapsRequired = 1
    press.numberOfTouchesRequired = 2
    let readPress = securely(press)
    check(readPress?.minimumPressDuration == 2 && readPress?.allowableMovement == 4 && readPress?.numberOfTapsRequired == 1 && readPress?.numberOfTouchesRequired == 2,
          "a long press reads back")
    check(securely(UILongPressGestureRecognizer(target: nil, action: nil))?.numberOfTapsRequired == 0, "a new one with no taps before it")

    let pan = UIPanGestureRecognizer(target: nil, action: nil)
    check(keys(pan) == common.union(["UIPanGestureRecognizer.allowedScrollTypesMask"]), "a new pan's archive")
    pan.minimumNumberOfTouches = 2
    pan.maximumNumberOfTouches = 3
    pan.allowedScrollTypesMask = .continuous
    let readPan = securely(pan)
    check(readPan?.minimumNumberOfTouches == 2 && readPan?.maximumNumberOfTouches == 3 && readPan?.allowedScrollTypesMask == .continuous, "a pan reads back")

    let swipe = UISwipeGestureRecognizer(target: nil, action: nil)
    check(keys(swipe) == common, "a new swipe's archive")
    swipe.direction = [.left, .up]
    swipe.numberOfTouchesRequired = 2
    let readSwipe = securely(swipe)
    check(readSwipe?.direction == [.left, .up] && readSwipe?.numberOfTouchesRequired == 2, "a swipe reads back")

    let edge = UIScreenEdgePanGestureRecognizer(target: nil, action: nil)
    check(edge.delaysTouchesBegan && edge.maximumNumberOfTouches == 1 && Set(edge.allowedTouchTypes.map(\.intValue)) == [0, 1, 3],
          "a new edge pan holds touches back, and takes one finger and no pen")
    edge.edges = [.left, .bottom]
    let readEdge = securely(edge)
    check(readEdge?.edges == [.left, .bottom] && readEdge?.delaysTouchesBegan == true && readEdge?.maximumNumberOfTouches == 1, "an edge pan reads back")

    for other in [UIPinchGestureRecognizer(target: nil, action: nil), UIRotationGestureRecognizer(target: nil, action: nil), UIHoverGestureRecognizer(target: nil, action: nil)] {
        check(keys(other).subtracting(common).isEmpty && securely(other).map { type(of: $0) == type(of: other) } == true, "\(type(of: other)) reads back")
    }

    let own = ArchivedTap(target: nil, action: nil)
    check(ArchivedTap.made == 1 && own.numberOfTapsRequired == 4, "a program's recognizer is set up once")
    own.numberOfTapsRequired = 5
    check((unarchived(own) as? ArchivedTap)?.numberOfTapsRequired == 5 && ArchivedTap.made == 2, "and reads back as its class")

    for type in [UIGestureRecognizer.self, UITapGestureRecognizer.self, UIPanGestureRecognizer.self, UIScreenEdgePanGestureRecognizer.self] {
        let (made, calls) = callsOfInit(type)
        check(calls == 1 && made.view == nil, "\(type)'s init goes through the initializer with a target: \(calls)")
    }

    ArchivedTap.made = 0
    for made in [ArchivedTap(), madeWithNothing(ArchivedTap.self)] {
        check(made.numberOfTapsRequired == 4, "a program's tap made with init is set up by its initializer with a target")
    }
    check(ArchivedTap.made == 2, "once each: \(ArchivedTap.made)")
    for made in [LeftEdgePan(), madeWithNothing(LeftEdgePan.self)] {
        check(made.edges == .left && made.kept == 7 && made.maximumNumberOfTouches == 1 && made.delaysTouchesBegan, "and so is an edge pan")
    }
    check(LeftEdgePan.made == 2, "once each: \(LeftEdgePan.made)")
    for made in [NamedPan(), madeWithNothing(NamedPan.self)] { check(made.name == "named" && made.kept == 7, "a program's pan may have an init of its own") }
    check(NamedPan.made == 2, "which is called once each: \(NamedPan.made)")

    let view = UIView(frame: CGRect(x: 0, y: 0, width: 5, height: 5))
    view.addGestureRecognizer(tap)
    check((unarchived(view) as? UIView)?.gestureRecognizers?.isEmpty ?? true, "a view's archive leaves its recognizers out")
}
