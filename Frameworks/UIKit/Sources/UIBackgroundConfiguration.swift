import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension __UIBackgroundConfiguration {
    @nonobjc final let backgroundRecord = BackgroundRecord()

    /// Makes a clear background with square corners and no stroke.
    @objc public override init() {
        super.init()
    }

    /// Reads what `encode(with:)` writes.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let record = backgroundRecord
        record.cornerRadius = CGFloat(coder.decodeDouble(forKey: "cornerRadius"))
        record.strokeWidth = CGFloat(coder.decodeDouble(forKey: "strokeWidth"))
        record.strokeOutset = CGFloat(coder.decodeDouble(forKey: "strokeOutset"))
        record.insets = coder.decodeDirectionalEdgeInsets(forKey: "backgroundInsets")
        record.marginEdges = NSDirectionalRectEdge(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "edgesAddingLayoutMarginsToBackgroundInsets")))
        record.backgroundColor = coder.decodeObject(of: UIColor.self, forKey: "backgroundColor")
        record.programSetColor = coder.decodeBool(forKey: "programSetBackgroundColor")
        record.strokeColor = coder.decodeObject(of: UIColor.self, forKey: "strokeColor")
        record.visualEffect = coder.decodeObject(of: UIVisualEffect.self, forKey: "visualEffect")
        record.image = coder.decodeObject(of: UIImage.self, forKey: "image")
        record.imageContentMode = UIView.ContentMode(rawValue: coder.decodeInteger(forKey: "imageContentMode")) ?? .scaleToFill
        if let shadow = coder.decodeObject(of: __UIShadowProperties.self, forKey: "shadowProperties") { record.shadow.take(shadow) }
    }

    /// Writes every value but the transformers and the program's own view.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let record = backgroundRecord
        coder.encode(Double(record.cornerRadius), forKey: "cornerRadius")
        coder.encode(Double(record.strokeWidth), forKey: "strokeWidth")
        coder.encode(Double(record.strokeOutset), forKey: "strokeOutset")
        coder.encode(record.insets, forKey: "backgroundInsets")
        coder.encode(Int(bitPattern: record.marginEdges.rawValue), forKey: "edgesAddingLayoutMarginsToBackgroundInsets")
        coder.encodeIfPresent(record.backgroundColor, forKey: "backgroundColor")
        coder.encode(record.programSetColor, forKey: "programSetBackgroundColor")
        coder.encodeIfPresent(record.strokeColor, forKey: "strokeColor")
        coder.encodeIfPresent(record.visualEffect, forKey: "visualEffect")
        coder.encodeIfPresent(record.image, forKey: "image")
        coder.encode(record.imageContentMode.rawValue, forKey: "imageContentMode")
        coder.encode(record.shadow, forKey: "shadowProperties")
    }

    /// Backgrounds can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy whose values can change apart from this one.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UIBackgroundConfiguration()
        copy.backgroundRecord.take(backgroundRecord)
        return copy
    }

    /// Backgrounds are equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIBackgroundConfiguration else { return false }
        return other === self || other.backgroundRecord.matches(backgroundRecord)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { Int(backgroundRecord.cornerRadius * 64) ^ Int(backgroundRecord.strokeWidth * 8) }

    /// Gives the background the values a factory starts with, from the table
    /// in `BackgroundPreset`, which the Swift factories read too.
    /// The configuration for a state, as the Swift overlay works it out where it is built in; otherwise a
    /// copy, as a background's own values do not depend on the state.
    @objc(updatedConfigurationForState:) func updatedConfiguration(for state: any __UIConfigurationState) -> Self {
        guard responds(to: #selector(_compatUpdatedConfiguration(for:))) else { return copy() as! Self }
        return _compatUpdatedConfiguration(for: state)
    }

    @objc(_compatApplyPreset:) func _compatApplyPreset(_ preset: Int) {
        let values = BackgroundPreset(rawValue: preset) ?? .clear
        let record = backgroundRecord
        record.preset = values
        record.backgroundColor = values.startingColor
        record.cornerRadius = CGFloat(values.cornerRadius)
        record.strokeColor = UIColor(white: CGFloat(values.strokeColor.white), alpha: CGFloat(values.strokeColor.alpha))
        record.strokeWidth = CGFloat(values.strokeWidth)
    }

    /// A view of the program's own.
    @objc var customView: UIView? {
        get { backgroundRecord.customView }
        set { backgroundRecord.customView = newValue }
    }

    /// The corner radius.
    @objc var cornerRadius: CGFloat {
        get { backgroundRecord.cornerRadius }
        set { backgroundRecord.cornerRadius = newValue }
    }

    /// The insets inside the view.
    @objc var backgroundInsets: NSDirectionalEdgeInsets {
        get { backgroundRecord.insets }
        set { backgroundRecord.insets = newValue }
    }

    /// The edges that add their layout margin to the insets.
    @objc var edgesAddingLayoutMarginsToBackgroundInsets: NSDirectionalRectEdge {
        get { backgroundRecord.marginEdges }
        set { backgroundRecord.marginEdges = newValue }
    }

    /// The fill color.
    @objc var backgroundColor: UIColor? {
        get { backgroundRecord.backgroundColor }
        set {
            backgroundRecord.backgroundColor = newValue
            backgroundRecord.programSetColor = true
        }
    }

    /// The fill color's transformer.
    @objc var backgroundColorTransformer: ((UIColor) -> UIColor)? {
        get { backgroundRecord.backgroundTransformer }
        set { backgroundRecord.backgroundTransformer = newValue }
    }

    /// The fill color, or the tint when there is none, through the transformer.
    @objc(resolvedBackgroundColorForTintColor:) func resolvedBackgroundColor(forTintColor tintColor: UIColor) -> UIColor {
        let color = backgroundRecord.backgroundColor ?? tintColor
        return backgroundRecord.backgroundTransformer?(color) ?? color
    }

    /// The blur or vibrancy effect.
    @objc var visualEffect: UIVisualEffect? {
        get { backgroundRecord.visualEffect }
        set { backgroundRecord.visualEffect = newValue }
    }

    /// The picture over the color.
    @objc var image: UIImage? {
        get { backgroundRecord.image }
        set { backgroundRecord.image = newValue }
    }

    /// How the picture is placed.
    @objc var imageContentMode: UIView.ContentMode {
        get { backgroundRecord.imageContentMode }
        set { backgroundRecord.imageContentMode = newValue }
    }

    /// The outline's color.
    @objc var strokeColor: UIColor? {
        get { backgroundRecord.strokeColor }
        set { backgroundRecord.strokeColor = newValue }
    }

    /// The outline color's transformer.
    @objc var strokeColorTransformer: ((UIColor) -> UIColor)? {
        get { backgroundRecord.strokeTransformer }
        set { backgroundRecord.strokeTransformer = newValue }
    }

    /// The outline's color, or the tint when there is none, through the transformer.
    @objc(resolvedStrokeColorForTintColor:) func resolvedStrokeColor(forTintColor tintColor: UIColor) -> UIColor {
        let color = backgroundRecord.strokeColor ?? tintColor
        return backgroundRecord.strokeTransformer?(color) ?? color
    }

    /// The outline's width.
    @objc var strokeWidth: CGFloat {
        get { backgroundRecord.strokeWidth }
        set { backgroundRecord.strokeWidth = newValue }
    }

    /// How far the outline sits outside.
    @objc var strokeOutset: CGFloat {
        get { backgroundRecord.strokeOutset }
        set { backgroundRecord.strokeOutset = newValue }
    }

    /// The shadow, which the program changes in place.
    @objc var shadowProperties: __UIShadowProperties { backgroundRecord.shadow }
}

/// The values of a background configuration.
final class BackgroundRecord {
    /// The preset a factory started the background from, which a state update follows.
    var preset = BackgroundPreset.clear
    var customView: UIView?
    var cornerRadius: CGFloat = 0
    var insets = NSDirectionalEdgeInsets()
    var backgroundColor: UIColor?
    /// Whether the program gave the color, clear and nil included, so that a button's style does not.
    var programSetColor = false
    var backgroundTransformer: ((UIColor) -> UIColor)?
    var visualEffect: UIVisualEffect?
    var image: UIImage?
    var strokeColor: UIColor?
    var strokeTransformer: ((UIColor) -> UIColor)?
    var strokeWidth: CGFloat = 0
    var strokeOutset: CGFloat = 0
    var marginEdges = NSDirectionalRectEdge()
    var imageContentMode = UIView.ContentMode.scaleToFill
    let shadow = __UIShadowProperties()

    /// Takes every value of another record.
    func take(_ other: BackgroundRecord) {
        preset = other.preset
        customView = other.customView
        cornerRadius = other.cornerRadius
        insets = other.insets
        backgroundColor = other.backgroundColor
        programSetColor = other.programSetColor
        backgroundTransformer = other.backgroundTransformer
        visualEffect = other.visualEffect
        image = other.image
        strokeColor = other.strokeColor
        strokeTransformer = other.strokeTransformer
        strokeWidth = other.strokeWidth
        strokeOutset = other.strokeOutset
        marginEdges = other.marginEdges
        imageContentMode = other.imageContentMode
        shadow.take(other.shadow)
    }

    /// Whether another record has the same values; transformers compare by presence.
    func matches(_ other: BackgroundRecord) -> Bool {
        customView === other.customView && cornerRadius == other.cornerRadius
            && insets.top == other.insets.top && insets.leading == other.insets.leading
            && insets.bottom == other.insets.bottom && insets.trailing == other.insets.trailing
            && backgroundColor == other.backgroundColor && strokeColor == other.strokeColor
            && (backgroundTransformer == nil) == (other.backgroundTransformer == nil)
            && (strokeTransformer == nil) == (other.strokeTransformer == nil)
            && visualEffect == other.visualEffect && image === other.image
            && strokeWidth == other.strokeWidth && strokeOutset == other.strokeOutset
            && marginEdges == other.marginEdges && imageContentMode == other.imageContentMode && shadow.isEqual(other.shadow)
    }
}

extension BackgroundPreset {
    /// The fill color a factory starts with, which follows the style.
    /// QUIRK: a list's cells have the color of a plain background, black or nearly so in the dark style, and a grouped list's a
    /// lighter one; observed in both styles on Mac Catalyst 27.0, pinned by runDarkStyleTests.
    var startingColor: UIColor {
        switch self {
        case .listCell, .listPlainCell: return .systemBackground
        case .listGroupedCell: return .secondarySystemGroupedBackground
        default: return UIColor(white: CGFloat(backgroundColor.white), alpha: CGFloat(backgroundColor.alpha))
        }
    }

    /// The gray of a selected cell, light and dark.
    static let selectedColor = UIColor { UIColor(white: $0.userInterfaceStyle == .dark ? 0.275 : 0.863, alpha: 1) }
}
