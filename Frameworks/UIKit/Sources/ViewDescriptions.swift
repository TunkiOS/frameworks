import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// What views, layout guides, images and image configurations print for themselves. The text is put together in
// UIKitPrivate; here are the values of each class that go in it.
//
// QUIRK: none of this is documented. The words, their order and which of them are left out were observed on Mac Catalyst
// 27.0 by reading `description` of objects with one value changed at a time, and are pinned by runObjectDescriptionTests.

/// An object's address as a number.
func addressNumber(_ object: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()) }

/// An object's class and address in brackets, whatever it would print for itself.
func briefly(_ object: AnyObject) -> String { "<\(NSStringFromClass(type(of: object))): 0x\(String(addressNumber(object), radix: 16))>" }

extension UIView {
    /// The view's line, with what its class adds.
    @nonobjc var describedInFull: String {
        let place = frame
        var text = ViewDescription(name: NSStringFromClass(type(of: self)), address: addressNumber(self),
                                   frame: (place.minX, place.minY, place.width, place.height), layer: briefly(layer))
        let anchor = layer.anchorPoint
        if anchor != CGPoint(x: 0.5, y: 0.5) { text.anchorPoint = (anchor.x, anchor.y) }
        text.transform = Self.numbers(of: layer.transform)
        text.clipsToBounds = clipsToBounds
        text.alpha = Double(alpha)
        text.isHidden = isHidden
        text.isOpaque = isOpaque
        text.autoresizing = autoresizingMask.rawValue
        text.autoresizesSubviews = autoresizesSubviews
        text.isUserInteractionEnabled = isUserInteractionEnabled
        text.tintColor = appearanceRecord.tint?.description
        text.tag = tag
        text.gestureRecognizers = gestureRecognizers.map { "<NSArray: 0x\(String(addressNumber($0 as NSArray), radix: 16))>" }
        text.animations = (layer.animationKeys() ?? []).compactMap { key in layer.animation(forKey: key).map { (key, briefly($0)) } }
        text.backgroundColor = backgroundColor?.description
        addClassValues(to: &text)
        return text.line + afterBrackets
    }

    /// The six numbers of an affine transform or the sixteen of another; none for the identity.
    @nonobjc private static func numbers(of t: CATransform3D) -> [Double] {
        if CATransform3DIsIdentity(t) { return [] }
        if CATransform3DIsAffine(t) {
            let flat = CATransform3DGetAffineTransform(t)
            return [flat.a, flat.b, flat.c, flat.d, flat.tx, flat.ty].map(Double.init)
        }
        return [t.m11, t.m12, t.m13, t.m14, t.m21, t.m22, t.m23, t.m24, t.m31, t.m32, t.m33, t.m34, t.m41, t.m42, t.m43, t.m44].map(Double.init)
    }

    /// The text a view shows and the values its class adds inside the brackets.
    @nonobjc private func addClassValues(to text: inout ViewDescription) {
        switch self {
        case let label as UILabel: text.text = label.text
        case let field as UITextField:
            text.text = field.text ?? ""
            if let placeholder = field.placeholder { text.details.append(("placeholder", placeholder)) }
            let borders = ["None", "Line", "Bezel", "RoundedRect"], border = Int(field.borderStyle.rawValue)
            text.details.append(("borderStyle", borders.indices.contains(border) ? borders[border] : "\(border)"))
        case let search as UISearchBar: text.text = search.text ?? ""
        case let cell as UITableViewCell: text.text = cell.cell.textLabel?.text
        case let images as UIImageView: text.details.append(("image", images.image?.describedInView ?? "<(null):0x0 (null) anonymous; (0 0)@0>"))
        case let list as UIListContentView: text.trailing.append("configuration = \(Self.describe(list))")
        case let slider as UISlider: text.trailing.append(String(format: "value: %f", Double(slider.value)))
        case let scroll as UIScrollView:
            if let written = scroll as? UITextView { text.text = written.text ?? "" }
            func numbers(_ values: CGFloat...) -> String { "{" + values.map { String(format: "%.17g", Double($0)) }.joined(separator: ", ") + "}" }
            let offset = scroll.contentOffset, size = scroll.contentSize, inset = scroll.adjustedContentInset
            text.trailing = ["contentOffset: \(numbers(offset.x, offset.y))", "contentSize: \(numbers(size.width, size.height))",
                             "adjustedContentInset: \(numbers(inset.top, inset.left, inset.bottom, inset.right))"]
            if let table = scroll as? UITableView {
                text.trailing.append("dataSource: \(table.dataSource.map { briefly($0) } ?? "(null)")")
            } else if let collection = scroll as? UICollectionView {
                text.trailing += ["layout: \(briefly(collection.collectionViewLayout))", "dataSource: \(collection.dataSource.map { briefly($0) } ?? "(null)")"]
            }
        default: break
        }
    }

    /// A list content view's configuration. The value of Swift's has the whole line; the package's target has no such value.
    @nonobjc private static func describe(_ list: UIListContentView) -> String {
#if SWIFT_PACKAGE
        list.__configuration.description
#else
        (list.configuration as AnyObject).description ?? ""
#endif
    }

    /// What a class adds after the closing bracket.
    @nonobjc private var afterBrackets: String {
        if let stack = self as? UIStackView {
            let isRow = stack.axis == .horizontal
            let distribution = switch stack.distribution {
            case .fill: "fill"
            case .fillEqually: "fillEqually"
            case .fillProportionally: "fillProportionally"
            case .equalSpacing: "equalSpacing"
            case .equalCentering: "equalCentering"
            @unknown default: "\(stack.distribution.rawValue)"
            }
            let alignment = switch stack.alignment {
            case .fill: "fill"
            case .leading: "leading"
            case .firstBaseline: "firstBaseline"
            case .center: "center"
            case .trailing: "trailing"
            case .lastBaseline: "lastBaseline"
            @unknown default: "\(stack.alignment.rawValue)"
            }
            return " axis=\(isRow ? "horiz" : "vert") distribution=\(distribution) alignment=\(alignment)"
                + (!isRow && stack.isBaselineRelativeArrangement ? " baselineRelative" : "") + (stack.isLayoutMarginsRelativeArrangement ? " layoutMarginsRelative" : "")
                + (stack.arrangedSubviews.isEmpty ? " NO ARRANGED SUBVIEWS" : "")
        }
        if let visual = self as? UIVisualEffectView {
            return (visual.effectRecord.contentAsked ? " clientRequestedContentView" : "") + " effect=\(visual.effect?.description ?? "none")"
        }
        return ""
    }
}

extension UILayoutGuide {
    /// The guide's line: its name, place and view, and whether a focus guide is enabled.
    @nonobjc final var describedInFull: String {
        let place = layoutFrame
        return LayoutGuideDescription.line(name: NSStringFromClass(type(of: self)), address: addressNumber(self), identifier: identifier,
                                           frame: (place.minX, place.minY, place.width, place.height), owner: owningView?.description)
            + ((self as? UIFocusGuide).map { ", isEnabled: \($0.isEnabled ? "YES" : "NO")" } ?? "")
    }
}

extension UIImage {
    /// The address, then where the image is from: a symbol, a file by its name, or neither.
    @nonobjc private final var source: String {
        if let symbol = record.symbolName { return "symbol(system: \(symbol))" }
        return record.fileName.map { "named(\($0))" } ?? "anonymous"
    }

    /// The image's line: where it is from, its size, its places and how it is drawn.
    @nonobjc final var describedInFull: String {
        func number(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }
        var places: [String] = []
        if let baseline = record.baseline { places.append("baseline=\(number(baseline))") }
        let inset = alignmentRectInsets
        if [inset.top, inset.left, inset.bottom, inset.right].contains(where: { $0 != 0 }) { places.append("alignmentRectInsets={\([inset.top, inset.left, inset.bottom, inset.right].map(number).joined(separator: ", "))}") }
        let mode = switch renderingMode {
        case .alwaysTemplate: "alwaysTemplate"
        case .alwaysOriginal: "alwaysOriginal"
        default: isSymbolImage ? "automatic(template)" : "automatic(original)"
        }
        // A symbol shows its configuration, and any other image one that is a symbol's.
        let shown = isSymbolImage || record.configuration is SymbolConfiguration ? record.configuration : nil
        return "<\(NSStringFromClass(type(of: self))):0x\(String(addressNumber(self), radix: 16)) \(source) {\(number(size.width)), \(number(size.height))}"
            + (places.isEmpty ? "" : " " + places.joined(separator: ","))
            + (shown.map { " config=<\($0.description)>" } ?? "")
            + " renderingMode=\(mode)>"
    }

    /// The short line a menu and an action give their image: a symbol by its name, any other by its address alone.
    @nonobjc final var describedInMenu: String {
        "<UIImage: 0x\(String(addressNumber(self), radix: 16))\(record.symbolName.map { "; symbol = (\($0))" } ?? "")>"
    }

    /// The shorter line an image view gives its image.
    @nonobjc final var describedInView: String {
        func number(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }
        let kind = isSymbolImage ? "symbol" : cgImage != nil ? "CGImage" : ciImage != nil ? "CIImage" : "(null)"
        let name = (record.symbolName ?? record.fileName).map { "\"\($0)\"" } ?? "anonymous"
        return "<\(NSStringFromClass(type(of: self))):0x\(String(addressNumber(self), radix: 16)) \(kind) \(name); "
            + "(\(number(size.width)) \(number(size.height)))@\(number(scale))>"
    }
}

extension UIImage.Configuration {
    /// The values set, joined by commas, or a word for none.
    @nonobjc final var describedInFull: String {
        var parts = SymbolConfigurationDescription.parts(of: record.symbol) { ($0.base as AnyObject).description ?? "" }
        if let traits = record.traits { parts.append("traits=(\(TraitDescription.describe(traits.values)))") }
        if let locale = record.locale { parts.append("locale=(\(locale.identifier))") }
        return parts.isEmpty ? "unspecified" : parts.joined(separator: ", ")
    }
}

/// What a collection view's layout attributes print for themselves.
enum LayoutAttributesText {
    static func line(of attributes: UICollectionViewLayoutAttributes) -> String {
        func number(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }
        let path = attributes.indexPath, frame = attributes.frame
        var fields = ["index path: (\(path.isEmpty ? "null" : path.map(String.init).joined(separator: "-")))"]
        if path.isEmpty || attributes.representedElementCategory != .cell { fields.append("element kind: (\(attributes.representedElementKind ?? "(null)"))") }
        fields.append("frame = (\(number(frame.minX)) \(number(frame.minY)); \(number(frame.width)) \(number(frame.height)))")
        if !CATransform3DIsIdentity(attributes.transform3D) {
            let flat = attributes.transform
            fields.append(CATransform3DIsAffine(attributes.transform3D)
                ? "transform = [\([flat.a, flat.b, flat.c, flat.d, flat.tx, flat.ty].map { String(format: "%.17g", Double($0)) }.joined(separator: ", "))]" : "non-affine transform")
        }
        if attributes.isHidden { fields.append("hidden = YES") }
        if attributes.alpha != 1 { fields.append("alpha = \(number(attributes.alpha))") }
        if attributes.zIndex != 0 { fields.append("zIndex = \(attributes.zIndex)") }
        return "<\(NSStringFromClass(type(of: attributes))): 0x\(String(addressNumber(attributes), radix: 16)); \(fields.joined(separator: "; "))>"
    }
}
