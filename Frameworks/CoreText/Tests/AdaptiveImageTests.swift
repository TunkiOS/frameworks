import CoreText
import Foundation
import ImageIO

/// A red square in a format, whose TIFF metadata has these names.
private func image(_ format: String, identifier: String? = nil, description: String? = nil) -> Data {
    let context = CGContext(data: nil, width: 64, height: 64, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
    context.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
    var tiff: [CFString: Any] = [:]
    tiff[kCGImagePropertyTIFFDocumentName] = identifier
    tiff[kCGImagePropertyTIFFImageDescription] = description
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data, format as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, context.makeImage()!, [kCGImagePropertyTIFFDictionary: tiff] as CFDictionary)
    CGImageDestinationFinalize(destination)
    return data as Data
}

@available(macOS 15.0, *)
private func names(_ data: Data) -> [String] {
    let glyph = AttributedString.AdaptiveImageGlyph(imageContent: data)
    check(glyph.imageContent == (glyph.contentIdentifier.isEmpty ? Data() : data))
    return [glyph.contentIdentifier, glyph.contentDescription]
}

@available(macOS 15.0, *)
func checkAdaptiveImageNames() {
    // The system remembers the description of an identifier, so each image has its own.
    for format in ["public.heic", "public.png", "public.jpeg", "public.tiff"] {
        check(names(image(format, identifier: "id of \(format)", description: "a square")) == ["id of \(format)", "a square"], format)
    }
    check(names(image("public.heic", identifier: "no description")) == ["no description", ""])
    check(names(image("public.heic", description: "no identifier")) == ["", ""])
    check(names(image("public.heic")) == ["", ""])
    check(names(Data([1, 2, 3])) == ["", ""])
}

@available(macOS 15.0, *)
func checkAdaptiveImageValues() {
    typealias Glyph = AttributedString.AdaptiveImageGlyph
    let glyph = Glyph(imageContent: image("public.heic", identifier: "a value", description: "a square"))
    let sameName = Glyph(imageContent: image("public.png", identifier: "a value", description: "a square"))
    check(glyph != sameName && glyph == Glyph(imageContent: glyph.imageContent))
    check(Glyph(imageContent: Data([1])) == Glyph(imageContent: Data([2])))
    let object = try! JSONSerialization.jsonObject(with: JSONEncoder().encode(glyph)) as! [String: String]
    check(object == ["contentIdentifier": "a value", "contentDescription": "a square", "imageContent": glyph.imageContent.base64EncodedString()])
    // What is decoded is taken as it is, and all of it has to be there.
    func decoded(_ json: String) -> Glyph? { try? JSONDecoder().decode(Glyph.self, from: Data(json.utf8)) }
    let other = decoded(#"{"contentIdentifier":"X","contentDescription":"Y","imageContent":"AQID"}"#)
    check(other?.contentIdentifier == "X" && other?.contentDescription == "Y" && other?.imageContent == Data([1, 2, 3]))
    check(decoded(#"{"imageContent":"AQID"}"#) == nil && decoded(#"{"contentIdentifier":"X","imageContent":"AQID"}"#) == nil)
}

// The conversions, by the names programs link to them by: no public header declares the class.
@available(macOS 15.0, *)
@_silgen_name("$sSo20CTAdaptiveImageGlyphC8CoreTextE09_adaptivebC014convertingFromAB10Foundation16AttributedStringVACE08AdaptivebC0V_tFZ")
private func object(convertingFrom glyph: AttributedString.AdaptiveImageGlyph) -> NSObject?
@available(macOS 15.0, *)
@_silgen_name("$s10Foundation16AttributedStringV8CoreTextE18AdaptiveImageGlyphV15_convertingFromAFSo010CTAdaptivegH0C_tcfC")
private func glyph(convertingFrom object: __owned NSObject) -> AttributedString.AdaptiveImageGlyph

@available(macOS 15.0, *)
func checkAdaptiveImageObjects() {
    let data = image("public.heic", identifier: "an object", description: "a square")
    func isGlyph(_ object: NSObject?) -> Bool {
        object.map { NSStringFromClass(Swift.type(of: $0)) } == "CTAdaptiveImageGlyph" && object?.value(forKey: "imageContent") as? Data == data
            && object?.value(forKey: "contentIdentifier") as? String == "an object" && object?.value(forKey: "contentDescription") as? String == "a square"
    }
    guard let type = NSClassFromString("CTAdaptiveImageGlyph") as? NSObject.Type else { return check(false) }
    guard let made = object(convertingFrom: .init(imageContent: data)) else { return check(false) }
    check(isGlyph(made))
    let back = glyph(convertingFrom: made)
    check(back.imageContent == data && back.contentIdentifier == "an object" && back.contentDescription == "a square")
    check(object(convertingFrom: .init(imageContent: image("public.heic"))) == nil)
    check(object(convertingFrom: .init(imageContent: Data())) == nil)

    let copy = made.copy() as? NSObject
    check(isGlyph(copy) && copy !== made && copy != made)
    let archive = try! NSKeyedArchiver.archivedData(withRootObject: made, requiringSecureCoding: true)
    let unarchived = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [type], from: archive)
    check(isGlyph(unarchived as? NSObject))
    let objects = (try! PropertyListSerialization.propertyList(from: archive, format: nil) as! [String: Any])["$objects"] as! [Any]
    check(objects.contains { ($0 as? [String: Any]).map { Set($0.keys) } == ["$class", "NS.contentIdentifier", "NS.imageContent"] })
}
