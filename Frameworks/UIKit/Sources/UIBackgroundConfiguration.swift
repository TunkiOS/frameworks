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

    /// Reads the corner radius, insets and stroke sizes; colors, images and views are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        backgroundRecord.cornerRadius = CGFloat(coder.decodeDouble(forKey: "cornerRadius"))
        backgroundRecord.strokeWidth = CGFloat(coder.decodeDouble(forKey: "strokeWidth"))
        backgroundRecord.strokeOutset = CGFloat(coder.decodeDouble(forKey: "strokeOutset"))
        backgroundRecord.insets = NSDirectionalEdgeInsets(
            top: CGFloat(coder.decodeDouble(forKey: "insetTop")), leading: CGFloat(coder.decodeDouble(forKey: "insetLeading")),
            bottom: CGFloat(coder.decodeDouble(forKey: "insetBottom")), trailing: CGFloat(coder.decodeDouble(forKey: "insetTrailing")))
    }

    /// Writes the corner radius, insets and stroke sizes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(backgroundRecord.cornerRadius), forKey: "cornerRadius")
        coder.encode(Double(backgroundRecord.strokeWidth), forKey: "strokeWidth")
        coder.encode(Double(backgroundRecord.strokeOutset), forKey: "strokeOutset")
        coder.encode(Double(backgroundRecord.insets.top), forKey: "insetTop")
        coder.encode(Double(backgroundRecord.insets.leading), forKey: "insetLeading")
        coder.encode(Double(backgroundRecord.insets.bottom), forKey: "insetBottom")
        coder.encode(Double(backgroundRecord.insets.trailing), forKey: "insetTrailing")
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
        record.backgroundColor = UIColor(white: CGFloat(values.backgroundColor.white), alpha: CGFloat(values.backgroundColor.alpha))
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

    /// The fill color.
    @objc var backgroundColor: UIColor? {
        get { backgroundRecord.backgroundColor }
        set { backgroundRecord.backgroundColor = newValue }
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
}

/// The values of a background configuration.
final class BackgroundRecord {
    /// The preset a factory started the background from, which a state update follows.
    var preset = BackgroundPreset.clear
    var customView: UIView?
    var cornerRadius: CGFloat = 0
    var insets = NSDirectionalEdgeInsets()
    var backgroundColor: UIColor?
    var backgroundTransformer: ((UIColor) -> UIColor)?
    var visualEffect: UIVisualEffect?
    var image: UIImage?
    var strokeColor: UIColor?
    var strokeTransformer: ((UIColor) -> UIColor)?
    var strokeWidth: CGFloat = 0
    var strokeOutset: CGFloat = 0

    /// Takes every value of another record.
    func take(_ other: BackgroundRecord) {
        preset = other.preset
        customView = other.customView
        cornerRadius = other.cornerRadius
        insets = other.insets
        backgroundColor = other.backgroundColor
        backgroundTransformer = other.backgroundTransformer
        visualEffect = other.visualEffect
        image = other.image
        strokeColor = other.strokeColor
        strokeTransformer = other.strokeTransformer
        strokeWidth = other.strokeWidth
        strokeOutset = other.strokeOutset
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
    }
}
