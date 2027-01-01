import Foundation
import CoreGraphics
import QuartzCore

// A view in an archive. The keys, which values are written and when, and how
// each is read, were recorded from the system's UIKit on Mac Catalyst 27.0:
// archiving views with NSKeyedArchiver, and decoding views from a coder that
// logs what it is asked for. Geometry is kept as its text form, as
// NSCoder's geometry methods keep it. Tests/ViewArchivingTests.swift pins them.

/// The keys of a view's archive.
enum ViewArchiveKey {
    static let frame = "UIFrame"
    static let bounds = "UIBounds"
    static let center = "UICenter"
    static let transform = "UITransform"
    static let tint = "UITintColor"
    static let subviews = "UISubviews"
    static let opaque = "UIOpaque"
    static let hidden = "UIHidden"
    static let background = "UIBackgroundColor"
    static let tag = "UITag"
    static let interactionDisabled = "UIUserInteractionDisabled"
    static let multipleTouch = "UIMultipleTouchEnabled"
    static let exclusiveTouch = "UIExclusiveTouch"
    static let autoresizeSubviews = "UIAutoresizeSubviews"
    static let autoresizingMask = "UIAutoresizingMask"
    static let alpha = "UIAlpha"
    static let clearsContext = "UIClearsContextBeforeDrawing"
    static let contentMode = "UIContentMode"
    static let contentStretch = "UIContentStretch"
    static let clips = "UIClipsToBounds"
    static let noAutoresizingConstraints = "UIViewDoesNotTranslateAutoresizingMaskIntoConstraints"
    static let constraints = "UIViewAutolayoutConstraints"
    static let hugging = "UIViewContentHuggingPriority"
    static let compression = "UIViewContentCompressionResistancePriority"
    static let guides = "UIViewLayoutGuides"
    static let margins = "UIViewLayoutMargins"
    static let marginsAreDirectional = "UIViewLayoutMarginsAreDirectional"
    static let preservesSpecificMargins = "UIViewPreservesSpecificSuperviewMargins"
    static let preservesMargins = "UIViewPreservesSuperviewMargins"
    static let insetsFromSafeArea = "UIViewInsetsLayoutMarginsFromSafeArea"
    static let restoration = "UIRestorationIdentifier"
    static let semantic = "UIViewSemanticContentAttribute"
    static let overrides = "UIViewLocalOverrideTraitCollection"
}

extension UIView {
    /// Reads the view's values from an archive, defaults where a key is missing.
    @nonobjc func decodeView(from coder: NSCoder) {
        typealias Key = ViewArchiveKey
        if coder.containsValue(forKey: Key.frame) {
            frame = coder.decodeCGRect(forKey: Key.frame)
        } else {
            bounds = coder.decodeCGRect(forKey: Key.bounds)
            center = coder.decodeCGPoint(forKey: Key.center)
            if coder.containsValue(forKey: Key.transform) { transform = coder.decodeCGAffineTransform(forKey: Key.transform) }
        }
        if let tint = coder.decodeObject(forKey: Key.tint) as? UIColor { tintColor = tint }
        if let views = coder.decodeObject(forKey: Key.subviews) as? [UIView] {
            for view in views { addSubview(view) }
        }
        isOpaque = coder.decodeBool(forKey: Key.opaque)
        isHidden = coder.decodeBool(forKey: Key.hidden)
        if let color = coder.decodeObject(forKey: Key.background) as? UIColor { backgroundColor = color }
        tag = coder.decodeInteger(forKey: Key.tag)
        isUserInteractionEnabled = !coder.decodeBool(forKey: Key.interactionDisabled)
        isMultipleTouchEnabled = coder.decodeBool(forKey: Key.multipleTouch)
        isExclusiveTouch = coder.decodeBool(forKey: Key.exclusiveTouch)
        autoresizesSubviews = coder.decodeBool(forKey: Key.autoresizeSubviews)
        autoresizingMask = UIView.AutoresizingMask(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: Key.autoresizingMask)))
        alpha = coder.containsValue(forKey: Key.alpha) ? CGFloat(coder.decodeFloat(forKey: Key.alpha)) : 1
        if coder.containsValue(forKey: Key.clearsContext) { archivedClearsContext = coder.decodeBool(forKey: Key.clearsContext) }
        contentMode = UIView.ContentMode(rawValue: coder.decodeInteger(forKey: Key.contentMode)) ?? .scaleToFill
        if coder.containsValue(forKey: Key.contentStretch) { archivedContentStretch = coder.decodeCGRect(forKey: Key.contentStretch) }
        clipsToBounds = coder.decodeBool(forKey: Key.clips)
        translatesAutoresizingMaskIntoConstraints = !coder.decodeBool(forKey: Key.noAutoresizingConstraints)
        if let constraints = coder.decodeObject(forKey: Key.constraints) as? [NSLayoutConstraint] { addConstraints(constraints) }
        if coder.containsValue(forKey: Key.hugging) {
            let priorities = coder.decodeCGSize(forKey: Key.hugging)
            setContentHuggingPriority(UILayoutPriority(Float(priorities.width)), for: .horizontal)
            setContentHuggingPriority(UILayoutPriority(Float(priorities.height)), for: .vertical)
        }
        if coder.containsValue(forKey: Key.compression) {
            let priorities = coder.decodeCGSize(forKey: Key.compression)
            setContentCompressionResistancePriority(UILayoutPriority(Float(priorities.width)), for: .horizontal)
            setContentCompressionResistancePriority(UILayoutPriority(Float(priorities.height)), for: .vertical)
        }
        if let guides = coder.decodeObject(forKey: Key.guides) as? [UILayoutGuide] {
            for guide in guides { addLayoutGuide(guide) }
        }
        if coder.containsValue(forKey: Key.margins) { layoutMargins = coder.decodeUIEdgeInsets(forKey: Key.margins) }
        if coder.containsValue(forKey: Key.preservesSpecificMargins) {
            layoutRecord.preservedMarginEdges = UIRectEdge(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: Key.preservesSpecificMargins))).intersection(.all)
        }
        if coder.containsValue(forKey: Key.insetsFromSafeArea) {
            insetsLayoutMarginsFromSafeArea = coder.decodeInteger(forKey: Key.insetsFromSafeArea) != 0
        }
        archivedRestorationIdentifier = coder.decodeObject(forKey: Key.restoration) as? String
        archivedSemanticContentAttribute = coder.decodeInteger(forKey: Key.semantic)
        if coder.decodeBool(forKey: Key.marginsAreDirectional) {
            let margins = ownMargins, mirrored = runsRightToLeft
            layoutRecord.directionalMargins = NSDirectionalEdgeInsets(top: margins.top, leading: mirrored ? margins.right : margins.left,
                                                                      bottom: margins.bottom, trailing: mirrored ? margins.left : margins.right)
        }
        if let traits = coder.decodeObject(forKey: Key.overrides) as? UITraitCollection { overrideUserInterfaceStyle = traits.userInterfaceStyle }
    }
}

extension UIView {
    // The values below are declared apart from this file and reached by
    // their Objective-C names, so that archiving does not depend on how
    // they are written.

    @nonobjc var archivedClearsContext: Bool {
        get { (value(forKey: "clearsContextBeforeDrawing") as? NSNumber)?.boolValue ?? true }
        set { setValue(NSNumber(value: newValue), forKey: "clearsContextBeforeDrawing") }
    }

    @nonobjc var archivedContentStretch: CGRect {
        get {
            var rect = CGRect(x: 0, y: 0, width: 1, height: 1)
            if let boxed = value(forKey: "contentStretch") as? NSValue { boxed.getValue(&rect, size: MemoryLayout<CGRect>.size) }
            return rect
        }
        set {
            var rect = newValue
            setValue(NSValue(bytes: &rect, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}"), forKey: "contentStretch")
        }
    }

    @nonobjc var archivedRestorationIdentifier: String? {
        get { value(forKey: "restorationIdentifier") as? String }
        set { setValue(newValue, forKey: "restorationIdentifier") }
    }

    @nonobjc var archivedSemanticContentAttribute: Int {
        get { (value(forKey: "semanticContentAttribute") as? NSNumber)?.intValue ?? 0 }
        set { setValue(NSNumber(value: newValue), forKey: "semanticContentAttribute") }
    }
}

@objc(UIViewArchiving) @implementation
extension UIView {
    /// Writes the view's values; a value at its default is left out, as the system leaves it out.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        typealias Key = ViewArchiveKey
        coder.encode(__NSStringFromCGRect(bounds), forKey: Key.bounds)
        coder.encode(__NSStringFromCGPoint(center), forKey: Key.center)
        if !transform.isIdentity { coder.encode(__NSStringFromCGAffineTransform(transform), forKey: Key.transform) }
        if let tint = appearanceRecord.tint { coder.encode(tint, forKey: Key.tint) }
        // The views of a text's attachments are made again by their providers.
        let attached = (self as? UITextView)?.extras.attachmentViews
        let given = subviews.filter { !($0 is any MadeBySuperview) && !(attached?.holds($0) ?? false) }
        if !given.isEmpty { coder.encode(given, forKey: Key.subviews) }
        if isOpaque { coder.encode(true, forKey: Key.opaque) }
        if isHidden { coder.encode(true, forKey: Key.hidden) }
        if let color = backgroundColor { coder.encode(color, forKey: Key.background) }
        if tag != 0 { coder.encode(tag, forKey: Key.tag) }
        if !isUserInteractionEnabled { coder.encode(true, forKey: Key.interactionDisabled) }
        if isMultipleTouchEnabled { coder.encode(true, forKey: Key.multipleTouch) }
        if isExclusiveTouch { coder.encode(true, forKey: Key.exclusiveTouch) }
        if autoresizesSubviews { coder.encode(true, forKey: Key.autoresizeSubviews) }
        if !autoresizingMask.isEmpty { coder.encode(Int(autoresizingMask.rawValue), forKey: Key.autoresizingMask) }
        if alpha != 1 { coder.encode(Float(alpha), forKey: Key.alpha) }
        if !archivedClearsContext { coder.encode(false, forKey: Key.clearsContext) }
        if contentMode != .scaleToFill { coder.encode(contentMode.rawValue, forKey: Key.contentMode) }
        let stretch = archivedContentStretch
        if stretch != CGRect(x: 0, y: 0, width: 1, height: 1) { coder.encode(__NSStringFromCGRect(stretch), forKey: Key.contentStretch) }
        if clipsToBounds { coder.encode(true, forKey: Key.clips) }
        if !translatesAutoresizingMaskIntoConstraints { coder.encode(true, forKey: Key.noAutoresizingConstraints) }
        let archived = constraints.filter(\.shouldBeArchived)
        if !archived.isEmpty { coder.encode(archived, forKey: Key.constraints) }
        let hugging = CGSize(width: CGFloat(contentHuggingPriority(for: .horizontal).rawValue),
                             height: CGFloat(contentHuggingPriority(for: .vertical).rawValue))
        if hugging != CGSize(width: 250, height: CGFloat(startingHeightHugging.rawValue)) { coder.encode(__NSStringFromCGSize(hugging), forKey: Key.hugging) }
        let compression = CGSize(width: CGFloat(contentCompressionResistancePriority(for: .horizontal).rawValue),
                                 height: CGFloat(contentCompressionResistancePriority(for: .vertical).rawValue))
        if compression != CGSize(width: 750, height: 750) { coder.encode(__NSStringFromCGSize(compression), forKey: Key.compression) }
        if !insetsEqual(ownMargins, UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)) { coder.encode(__NSStringFromUIEdgeInsets(ownMargins), forKey: Key.margins) }
        if hasLayoutRecord, layoutRecord.directionalMargins != nil { coder.encode(true, forKey: Key.marginsAreDirectional) }
        if preservesSuperviewLayoutMargins {
            // The edges, as a mask.
            coder.encode(Int(layoutRecord.preservedMarginEdges.intersection(.all).rawValue), forKey: Key.preservesSpecificMargins)
            coder.encode(true, forKey: Key.preservesMargins)
        }
        if !insetsLayoutMarginsFromSafeArea { coder.encode(0, forKey: Key.insetsFromSafeArea) }
        if let identifier = archivedRestorationIdentifier { coder.encode(identifier, forKey: Key.restoration) }
        coder.encode(archivedSemanticContentAttribute, forKey: Key.semantic)
        // QUIRK: of the traits a view overrides, only the interface style is written; observed on Mac Catalyst 27.0, pinned by
        // runViewStyleArchiveTests.
        if overrideUserInterfaceStyle != .unspecified {
            coder.encode(UITraitCollection(userInterfaceStyle: overrideUserInterfaceStyle), forKey: Key.overrides)
        }
    }
}
