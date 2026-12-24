import Foundation
import UIKit

// What reflection shows of an image reader's configuration, and how the value behaves as a
// program sees it. The expected text and results were recorded from the system's UIKit on Mac
// Catalyst 27.0 by running this same code against it, with addresses masked.

/// The text with every hexadecimal address replaced by `0x`.
private func masked(_ text: String) -> String {
    text.replacingOccurrences(of: "0x[0-9a-f]+", with: "0x", options: .regularExpression)
}

/// The labels of a value's reflected children, in order.
private func labels(_ value: Any) -> [String] {
    Mirror(reflecting: value).children.map { $0.label ?? "" }
}

/// The reflected child of a value with a label.
private func child(_ value: Any, _ label: String) -> Any? {
    Mirror(reflecting: value).children.first { $0.label == label }?.value
}

/// The box a configuration's one field holds.
private func box(_ configuration: UIImageReader.Configuration) -> AnyObject? {
    child(configuration, "__impl").flatMap { child($0, "wrapper") } as AnyObject?
}

/// The Objective-C configuration in a configuration's box.
private func object(_ configuration: UIImageReader.Configuration) -> NSObject? {
    box(configuration).flatMap { child($0, "impl") } as? NSObject
}

func runImageReaderReflectionTests() {
    let boxText = "<ObjCImplWrapper<UIImageReaderConfiguration> impl: <UIImageReaderConfiguration: 0x>>"
    let implText = "UIKit.WrappedObjCImpl<__C.UIImageReaderConfiguration>(wrapper: \(boxText))"

    // One stored field: a value around a box around the Objective-C object.
    var configuration = UIImageReader.Configuration()
    check(labels(configuration) == ["__impl"], "a configuration's reflected fields: \(labels(configuration))")
    check(Mirror(reflecting: configuration).displayStyle == .struct, "a configuration reflects as a struct")
    check(MemoryLayout<UIImageReader.Configuration>.size == 8, "a configuration is one reference wide")
    check(masked(String(describing: configuration)) == "Configuration(__impl: \(implText))", "a configuration prints as the system's: \(configuration)")
    check(masked(String(reflecting: configuration)) == "UIKit.UIImageReader.Configuration(__impl: \(implText))",
          "a configuration's debug text: \(String(reflecting: configuration))")
    var dumped = ""
    dump(configuration, to: &dumped)
    check(masked(dumped) == """
        ▿ UIKit.UIImageReader.Configuration
          ▿ __impl: UIKit.WrappedObjCImpl<__C.UIImageReaderConfiguration>
            ▿ wrapper: \(boxText) #0
              - impl: <UIImageReaderConfiguration: 0x> #1
                - super: NSObject

        """, "a configuration dumps as the system's: \(masked(dumped))")
    if let impl = child(configuration, "__impl"), let wrapper = box(configuration) {
        check(String(describing: type(of: impl)) == "WrappedObjCImpl<UIImageReaderConfiguration>", "the field's type: \(type(of: impl))")
        check(labels(impl) == ["wrapper"] && Mirror(reflecting: impl).displayStyle == .struct, "the field is a struct of one box")
        check(String(reflecting: type(of: wrapper)) == "UIKit.ObjCImplWrapper<__C.UIImageReaderConfiguration>", "the box's type: \(String(reflecting: type(of: wrapper)))")
        check(labels(wrapper) == ["impl"] && Mirror(reflecting: wrapper).displayStyle == .class, "the box is a class holding the object")
        check(!(wrapper is NSObject), "the box is not an Objective-C object")
        check(masked(String(describing: wrapper)) == boxText && masked(String(reflecting: wrapper)) == boxText, "the box describes itself and its object")
    } else {
        check(false, "a configuration reflects a box")
    }
    check(object(configuration).map { NSStringFromClass(type(of: $0)) } == "UIImageReaderConfiguration", "the box holds the Objective-C configuration")

    // The defaults, and the settings read back from the object.
    check(configuration.prefersHighDynamicRange && !configuration.preparesImagesForDisplay && configuration.preferredThumbnailSize == .zero
          && configuration.pixelsPerInch == 0, "the default settings")
    configuration.pixelsPerInch = 72.5
    check(configuration.pixelsPerInch == 72.5 && (object(configuration)?.value(forKey: "pixelsPerInch") as? Double) == 72.5,
          "a setting is kept on the object")
    check(masked(String(describing: configuration)) == "Configuration(__impl: \(implText))", "a changed configuration prints the same way")

    // A copy shares the box; a write to a value whose box is also held elsewhere makes a new box
    // and a new object, and leaves the old ones alone.
    var written = UIImageReader.Configuration()
    let copy = written
    let oldBox = box(written), oldObject = object(written)
    check(box(copy) === oldBox, "a copy shares the box")
    written.pixelsPerInch = 2
    written.preferredThumbnailSize = CGSize(width: 3, height: 4)
    written.prefersHighDynamicRange = false
    written.preparesImagesForDisplay = true
    check(box(written) !== oldBox && object(written) !== oldObject, "a write to a shared value takes a new box and object")
    check((oldObject?.value(forKey: "pixelsPerInch") as? Double) == 0 && (object(written)?.value(forKey: "pixelsPerInch") as? Double) == 2,
          "the old object keeps its settings")
    check(copy.pixelsPerInch == 0 && copy.preferredThumbnailSize == .zero && copy.prefersHighDynamicRange && !copy.preparesImagesForDisplay,
          "the copy is unchanged")
    check(written.pixelsPerInch == 2 && written.preferredThumbnailSize == CGSize(width: 3, height: 4) && !written.prefersHighDynamicRange
          && written.preparesImagesForDisplay, "the written value has every new setting")

    // Equality is by the four settings, not by the object.
    check(copy == UIImageReader.Configuration() && written != copy, "configurations compare by their settings")
    var back = UIImageReader.Configuration()
    back.pixelsPerInch = 5
    back.pixelsPerInch = 0
    check(back == UIImageReader.Configuration(), "a setting put back compares equal")
    var one = UIImageReader.Configuration(), other = UIImageReader.Configuration()
    one.preferredThumbnailSize = CGSize(width: 1, height: 2)
    other.preferredThumbnailSize = CGSize(width: 1, height: 2)
    check(one == other, "separately made configurations with the same settings are equal")
    other.prefersHighDynamicRange = false
    check(one != other, "a different dynamic range preference differs")
    other.prefersHighDynamicRange = true
    other.preparesImagesForDisplay = true
    check(one != other, "a different preparation differs")
    other.preparesImagesForDisplay = false
    other.preferredThumbnailSize = CGSize(width: 1, height: 3)
    check(one != other, "a different thumbnail size differs")

    // A reader takes the settings as they are when it is made.
    let reader = UIImageReader(configuration: written)
    check(reader.configuration == written && reader.configuration.pixelsPerInch == 2, "a reader answers the configuration it was given")
    check(object(reader.configuration) !== object(written), "a reader keeps its own object")
    written.pixelsPerInch = 9
    check(reader.configuration.pixelsPerInch == 2, "a later write does not reach the reader")
    check(labels(reader.configuration) == ["__impl"], "a reader's configuration reflects the same field")
}
