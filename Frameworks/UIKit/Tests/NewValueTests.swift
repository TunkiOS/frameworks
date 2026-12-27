import CoreGraphics
import Foundation
import ObjectiveC
import UIKit

// Objects made with nothing, as Objective-C code and a program's own subclasses make them. The expected values were
// recorded from the system's UIKit on Mac Catalyst 27.0 with the same calls.

/// An object made with `init`, which Swift does not offer for a class whose header says it is unavailable.
func madeWithNothing<Made: NSObject>(_ type: Made.Type) -> Made { (type as NSObject.Type).init() as! Made }

/// A value as Objective-C gives it: nil, where Swift would make an empty string of a property declared non-null.
private func value(_ key: String, of object: NSObject) -> Any? { object.value(forKey: key) }

/// A subclass of UIColor as Objective-C code writes one: it has only a Core Graphics color, red.
private let redInDisguise: UIColor.Type = {
    let type = objc_allocateClassPair(UIColor.self, "RedInDisguise", 0) as! UIColor.Type
    let red = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    let body: @convention(block) (UIColor) -> Unmanaged<CGColor> = { _ in Unmanaged.passUnretained(red) }
    class_addMethod(type, NSSelectorFromString("CGColor"), imp_implementationWithBlock(body), "^{CGColor=}@:")
    objc_registerClassPair(type)
    return type
}()

/// A subclass of UIColor whose own Core Graphics color is the one UIColor gives.
private let deferringColor: UIColor.Type = {
    typealias Getter = @convention(c) (UIColor, Selector) -> Unmanaged<CGColor>
    let type = objc_allocateClassPair(UIColor.self, "DeferringColor", 0) as! UIColor.Type
    let selector = NSSelectorFromString("CGColor")
    let inherited = unsafeBitCast(class_getMethodImplementation(UIColor.self, selector), to: Getter.self)
    let body: @convention(block) (UIColor) -> Unmanaged<CGColor> = { inherited($0, selector) }
    class_addMethod(type, selector, imp_implementationWithBlock(body), "^{CGColor=}@:")
    objc_registerClassPair(type)
    return type
}()

func runNewColorTests() {
    let empty = madeWithNothing(UIColor.self)
    check(empty.description.hasPrefix("<UIColor: 0x"), "a color with no values is described by its class")
    for color in [empty, madeWithNothing(redInDisguise), madeWithNothing(deferringColor)] {
        var (first, second, third, alpha) = (CGFloat(9), CGFloat(9), CGFloat(9), CGFloat(9))
        check(color.getRed(&first, green: &second, blue: &third, alpha: &alpha) && [first, second, third, alpha] == [9, 9, 9, 9],
              "\(type(of: color)): a color with no values answers yes for red, green and blue, and gives none")
        check(color.getWhite(&first, alpha: &alpha) && [first, alpha] == [9, 9], "\(type(of: color)): and for its gray level")
        check(color.getHue(&first, saturation: &second, brightness: &third, alpha: &alpha) && [first, second, third, alpha] == [9, 9, 9, 9],
              "\(type(of: color)): and for its hue")
    }
    check(empty.resolvedColor(with: UITraitCollection.current) === empty, "a color with no values resolves to itself")
    check(!UIColor.red.isEqual(empty), "a color is not equal to one with no values")
    check(empty.perform(#selector(UIColor.withAlphaComponent(_:)), with: nil) == nil, "a color with no values has no fainter form")
    check(raisesInChild { _ = empty.cgColor }, "a color with no values has no Core Graphics color")
    check(raisesInChild { empty.setFill() }, "a color with no values cannot be drawn with")
    check(raisesInChild { _ = empty.hash }, "a color with no values has no hash")
    check(raisesInChild { _ = empty.isEqual(UIColor.red) }, "a color with no values is not compared")
    check(raisesInChild { _ = empty.copy() }, "a color with no values is not copied")
    check((try? NSKeyedArchiver.archivedData(withRootObject: empty, requiringSecureCoding: false)) == nil,
          "a color with no values is not archived")

    let deferring = madeWithNothing(deferringColor)
    check(raisesInChild { _ = deferring.cgColor }, "a program's color that asks for UIColor's own Core Graphics color gets none")
    check(raisesInChild { deferring.setFill() }, "and cannot be drawn with")

    let own = madeWithNothing(redInDisguise)
    check(own.cgColor.components == [1, 0, 0, 1], "a program's color gives its own Core Graphics color")
    MainActor.assumeIsolated {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 2, height: 2))
        view.backgroundColor = own
        check(view.layer.backgroundColor?.components == [1, 0, 0, 1], "a view takes a program's own color")
        check(raisesInChild { view.backgroundColor = empty }, "a view does not take a color with no values")
    }
}

/// A rotor of a program's own that sets itself up in `init`.
private final class CountedRotor: UIAccessibilityCustomRotor {
    static nonisolated(unsafe) var made = 0
    override init() {
        CountedRotor.made += 1
        super.init()
        name = "counted"
    }
}

/// An element of a program's own that sets itself up in `init(accessibilityContainer:)`.
private final class NamedElement: UIAccessibilityElement {
    static nonisolated(unsafe) var made = 0
    override init(accessibilityContainer container: Any) {
        NamedElement.made += 1
        super.init(accessibilityContainer: container)
        accessibilityLabel = "named"
    }
}

@MainActor
private func testNewAccessibilityValues() {
    let rotor = madeWithNothing(UIAccessibilityCustomRotor.self)
    check(value("name", of: rotor) == nil && value("attributedName", of: rotor) == nil, "a new rotor has no name")
    rotor.name = "n"
    check(rotor.name == "n" && rotor.attributedName.string == "n", "a new rotor takes a name")
    check(CountedRotor().name == "counted" && CountedRotor.made == 1, "a program's rotor is set up once")

    let result = madeWithNothing(UIAccessibilityCustomRotorItemResult.self)
    check(result.targetElement == nil && result.targetRange == nil, "a new rotor result has no element")

    let element = madeWithNothing(UIAccessibilityElement.self)
    check(!element.isAccessibilityElement && element.accessibilityFrame == .zero && element.accessibilityFrameInContainerSpace == .zero,
          "an element with no container is not seen, and has empty frames")
    element.accessibilityFrame = CGRect(x: 1, y: 2, width: 3, height: 4)
    check(element.accessibilityFrameInContainerSpace.isNull, "setting an element's screen frame leaves none in its container")
    element.accessibilityFrameInContainerSpace = CGRect(x: 5, y: 6, width: 7, height: 8)
    check(element.accessibilityFrame == CGRect(x: 1, y: 2, width: 3, height: 4), "with no container in a window, the screen frame is the one set last")
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 9, height: 9))
    element.accessibilityContainer = view
    check(element.next === view, "an element's container is its next responder")
    let named = NamedElement(accessibilityContainer: view)
    check(named.accessibilityLabel == "named" && named.isAccessibilityElement && NamedElement.made == 1, "a program's element is set up once")

    let location = madeWithNothing(UIAccessibilityLocationDescriptor.self)
    check(value("name", of: location) == nil && value("attributedName", of: location) == nil && location.view == nil && location.point == .zero,
          "a new location descriptor is of nowhere")
    let first = UIAccessibilityLocationDescriptor(name: "n", point: CGPoint(x: 1, y: 2), in: view)
    let second = UIAccessibilityLocationDescriptor(name: "n", point: CGPoint(x: 1, y: 2), in: view)
    check(first.isEqual(second) && first.hash == second.hash, "location descriptors of one place are equal")
    check(!first.isEqual(UIAccessibilityLocationDescriptor(name: "n", point: .zero, in: view)), "those of two places are not")
    check(!location.isEqual(madeWithNothing(UIAccessibilityLocationDescriptor.self)) && location.isEqual(location), "nor are two of nowhere")
}

func runNewValueTests() {
    MainActor.assumeIsolated { testNewAccessibilityValues() }
    let attribution = madeWithNothing(UIEventAttribution.self)
    check(attribution.sourceIdentifier == 0 && value("sourceDescription", of: attribution) == nil && value("purchaser", of: attribution) == nil
            && value("destinationURL", of: attribution) == nil && value("reportEndpoint", of: attribution) == nil,
          "a new event attribution has no values")
    func attributed(_ identifier: UInt8 = 1, to address: String = "https://a.example", saying text: String = "d", by purchaser: String = "p") -> UIEventAttribution {
        UIEventAttribution(sourceIdentifier: identifier, destinationURL: URL(string: address)!, sourceDescription: text, purchaser: purchaser)
    }
    check(attributed().isEqual(attributed()) && attributed().hash == attributed().hash, "event attributions with the same values are equal")
    for other in [attributed(2), attributed(to: "https://b.example"), attributed(saying: "e"), attributed(by: "q"), attribution] {
        check(!attributed().isEqual(other), "and those with one other value are not: \(other.sourceIdentifier)")
    }

    // Shapes.
    let shape = ("UIShape" as NSString).makeWithNothing()!
    let rect = (NSClassFromString("UIShape")! as AnyObject).perform(NSSelectorFromString("rectShape"))!.takeUnretainedValue() as! NSObject
    check(shape.isEqual(rect) && shape.hash == rect.hash && shape.description == "UIShape.rect", "a new shape is a rectangle: \(shape)")
    let capsule = (NSClassFromString("UIShape")! as AnyObject).perform(NSSelectorFromString("capsuleShape"))!.takeUnretainedValue() as! NSObject
    check(capsule.description == "UIShape.capsule", "a shape is described by how it was made: \(capsule)")
    typealias Inset = @convention(c) (NSObject, Selector, UIEdgeInsets) -> Unmanaged<NSObject>
    let insetting = NSSelectorFromString("shapeByApplyingInsets:")
    let inset = unsafeBitCast(rect.method(for: insetting), to: Inset.self)
    let (once, again) = (inset(rect, insetting, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)).takeUnretainedValue(),
                         inset(rect, insetting, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)).takeUnretainedValue())
    check(once.description == "UIShape.inset(UIEdgeInsets(top: 1.0, left: 2.0, bottom: 3.0, right: 4.0), UIShape.rect",
          "a shape with insets is described with one parenthesis left open: \(once)")
    check(once.isEqual(again) && !once.isEqual(rect), "shapes are equal with the same insets")
    let context = ("UIShapeResolutionContext" as NSString).makeWithNothing()!
    let resolved = context.value(forKey: "contentShape") as? NSObject
    check(resolved?.description == "UIShape.Resolved.rect(frame: (0.0, 0.0, 0.0, 0.0))", "a new context has content of no size: \(resolved as Any)")

    // Print settings and destinations.
    let settings = UIPrintInfo.printInfo()
    settings.jobName = "j"
    settings.duplex = .longEdge
    let kept = archived(settings)
    check(kept["UIPrintInfoCopiesKey"] as? Int == 1 && kept["UIPrintInfoDuplexKey"] as? Int == settings.duplex.rawValue && kept["UIPrintInfoJobNameKey"] != nil,
          "an archive has print settings each under its key: \(kept)")
    let read = unarchived(settings) as? UIPrintInfo
    check(read?.jobName == "j" && read?.duplex == .longEdge, "print settings read back")
    let copied = settings.copy() as? UIPrintInfo
    check(copied !== settings && copied?.jobName == "j", "print settings copy to new ones")
    let destination = madeWithNothing(UIPrinterDestination.self)
    check(value("URL", of: destination) == nil && unarchived(destination) == nil, "a new destination has no address, and does not read back")
    destination.url = URL(string: "ipp://a/b")!
    destination.displayName = "nm"
    destination.txtRecord = Data([1])
    let readDestination = unarchived(destination) as? UIPrinterDestination
    check(readDestination?.url.absoluteString == "ipp://a/b" && readDestination?.displayName == "nm" && readDestination?.txtRecord == Data([1]),
          "a destination given an address reads back")

    // Keys.
    let key = MainActor.assumeIsolated { madeWithNothing(UIKey.self) }
    MainActor.assumeIsolated {
        check(value("characters", of: key) == nil && value("charactersIgnoringModifiers", of: key) == nil && key.keyCode.rawValue == 0,
              "a new key has no text")
        check(archived(key).keys.contains("_keyCode") && archived(key).keys.contains("_modifierFlags"), "a key is archived under the system's names")
        let written = NSKeyedArchiver(requiringSecureCoding: false)
        written.setClassName("UIKey", for: WrittenKey.self)
        written.encode(WrittenKey(), forKey: NSKeyedArchiveRootObjectKey)
        let reader = try? NSKeyedUnarchiver(forReadingFrom: written.encodedData)
        reader?.requiresSecureCoding = false
        let read = reader?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UIKey
        check(read?.characters == "A" && read?.charactersIgnoringModifiers == "a" && read?.modifierFlags == .shift, "a key reads back from the system's archive")
        check(read?.description.hasSuffix(": characters=A, unmodified=a, keyCode=4, modifierFlags=131072>") == true, "a key's description: \(read as Any)")
    }
}

/// Writes what the system's UIKit writes for shift and A.
@objc(WrittenKeyForTests) private final class WrittenKey: NSObject, NSCoding {
    override init() { super.init() }
    init?(coder: NSCoder) { nil }
    func encode(with coder: NSCoder) {
        coder.encode(4, forKey: "_keyCode")
        coder.encode(0x20000, forKey: "_modifierFlags")
        coder.encode("A", forKey: "_modifiedInput")
        coder.encode("a", forKey: "_unmodifiedInput")
    }
}

/// The object an archive of another reads back as, without secure coding.
func unarchived(_ object: Any) -> Any? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
}

private extension NSString {
    /// An object of the class of this name, made with `init`.
    func makeWithNothing() -> NSObject? { (NSClassFromString(self as String) as? NSObject.Type)?.init() }
}
