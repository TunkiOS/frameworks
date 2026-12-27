import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// An effect view: a blur is a backdrop layer with filters and grays over it,
// vibrancy a filter on the content view's layer, and a color effect the
// content view's color. Glass is kept and shows nothing. The content view
// always fills the effect view.

/// The view whose layer shows what is behind it.
private final class EffectBackdropView: UIView, MadeBySuperview {
    override class var layerClass: AnyClass { CABackdropLayer.self }
}

/// A gray over the backdrop.
private final class EffectToneView: UIView, MadeBySuperview {}

/// The view subviews go in, which the effect view archives apart from its subviews.
private final class EffectContentView: UIView, MadeBySuperview {
    /// It is archived as a plain view, a class any program has.
    override var classForCoder: AnyClass { UIView.self }
}

/// What an effect view holds besides the view's own state.
final class VisualEffectViewRecord {
    var effect: UIVisualEffect?
    /// What is between what is behind and the content, from the bottom.
    var behind: [UIView] = []
    /// What the views and filters show at present, so that they are only made anew when that changes.
    var blur: BlurRecipe?
    var vibrancy = VibrancyRecipe.plain
    /// Whether the effect gave the content view its tint, or its color.
    var tintsContent = false, colorsContent = false
    /// Whether the program has asked for the content view.
    var contentAsked = false
    var content: UIView = EffectContentView(frame: .zero)
}

@objc @implementation
extension UIVisualEffectView {
    @nonobjc final let effectRecord = VisualEffectViewRecord()

    /// An effect view of zero size with the effect.
    @objc(initWithEffect:) init(effect: UIVisualEffect?) {
        super.init(frame: .zero)
        setUpEffectViews()
        self.effect = effect
    }

    /// An effect view at a frame with no effect.
    /// QUIRK: the view is made by `initWithEffect:`, so that a subclass sets itself up there for every new view; observed
    /// with a subclass on Mac Catalyst 27.0, pinned by runMadeViewTests.
    @objc(initWithFrame:) override convenience init(frame: CGRect) {
        self.init(effect: nil)
        self.frame = frame
    }

    /// An effect view read from an archive: the view's own values, its effect, and what is in the content view.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        // The view read becomes the content view, with all its values and what refers to it in the archive.
        if let content = coder.decodeObject(of: UIView.self, forKey: "UIVisualEffectViewContentView"), type(of: content) == UIView.self {
            effectRecord.content = handOver(content, as: EffectContentView.self as UIView.Type)
            effectRecord.contentAsked = true
        }
        setUpEffectViews()
        // What the effect colors was archived as it was, which a program may have changed since.
        let content = effectRecord.content, color = content.backgroundColor, tint = content.appearanceRecord.tint
        effect = coder.decodeObject(of: UIVisualEffect.self, forKey: "UIVisualEffectViewEffect")
        if let color { content.backgroundColor = color }
        if let tint { content.tintColor = tint }
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the view's values, its effect and its content view, which is not among the subviews written.
    /// QUIRK: a view cannot be in a secure archive, and the content view stops one from being written once the program has
    /// asked for it; until then the effect view can be; observed on Mac Catalyst 27.0, pinned by runMadeViewTests.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        if effectRecord.contentAsked || !coder.requiresSecureCoding { coder.encode(effectRecord.content, forKey: "UIVisualEffectViewContentView") }
        if let effect = effectRecord.effect { coder.encode(effect, forKey: "UIVisualEffectViewEffect") }
    }

    /// The view to add subviews to.
    @objc var contentView: UIView {
        effectRecord.contentAsked = true
        return effectRecord.content
    }

    /// The effect shown, kept as a copy.
    @objc var effect: UIVisualEffect? {
        get { effectRecord.effect }
        set {
            effectRecord.effect = newValue?.copy() as? UIVisualEffect
            applyEffect()
        }
    }

    @nonobjc private final func setUpEffectViews() { fill(with: effectRecord.content, at: 0) }

    /// Puts a view under the content that always has the effect view's size.
    @nonobjc private final func fill(with view: UIView, at index: Int) {
        view.frame = CGRect(origin: .zero, size: bounds.size)
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(view, at: index)
    }

    /// A light interface and a dark one have different blurs.
    @nonobjc final func effectTraitsChanged() {
        if effectRecord.effect is UIBlurEffect || effectRecord.effect is UIVibrancyEffect { applyEffect() }
    }

    /// Shows the effect.
    @nonobjc private final func applyEffect() {
        let dark = traitCollection.userInterfaceStyle == .dark, record = effectRecord
        show((record.effect as? UIBlurEffect).map { BlurRecipe(style: $0.blurStyle, dark: dark) })
        if let vibrancy = record.effect as? UIVibrancyEffect {
            show(VibrancyRecipe(blurStyle: vibrancy.blurStyle, style: vibrancy.vibrancyStyle, dark: dark))
            // QUIRK: the content view's tint is white, or a gray for labels over a material; observed on Mac
            // Catalyst 27.0, pinned by runEffectDrawingTests.
            let tint = VibrancyRecipe.contentTint(blurStyle: vibrancy.blurStyle, style: vibrancy.vibrancyStyle, dark: dark)
            record.content.tintColor = UIColor(white: CGFloat(tint.white), alpha: CGFloat(tint.alpha))
            record.tintsContent = true
        } else {
            show(.plain)
            if record.tintsContent { record.content.tintColor = nil }
            record.tintsContent = false
        }
        // QUIRK: a color effect colors the content view; observed on Mac
        // Catalyst 27.0, pinned by runVisualEffectTests.
        if let color = record.effect as? UIColorEffect {
            record.content.backgroundColor = color.color
            record.colorsContent = true
        } else if record.colorsContent {
            record.content.backgroundColor = nil
            record.colorsContent = false
        }
    }

    /// Makes the backdrop and the grays over it.
    @nonobjc private final func show(_ blur: BlurRecipe?) {
        guard blur != effectRecord.blur else { return }
        effectRecord.blur = blur
        effectRecord.behind.forEach { $0.removeFromSuperview() }
        effectRecord.behind = []
        guard let blur else { return }
        let backdrop = EffectBackdropView(frame: .zero)
        backdrop.backgroundColor = blur.base.map(EffectFilters.color)
        var filters = [EffectFilters.blur(blur.radius)]
        if let amount = blur.saturation { filters.append(EffectFilters.make("colorSaturate", ["inputAmount": amount])) }
        backdrop.layer.filters = filters
        let tones = blur.tones.map { tone -> UIView in
            let view = EffectToneView(frame: .zero)
            view.backgroundColor = EffectFilters.color(tone)
            switch tone.mix {
            case .over: break
            case .darken: view.layer.compositingFilter = "darkenBlendMode"
            case .lighten: view.layer.compositingFilter = "lightenBlendMode"
            }
            return view
        }
        effectRecord.behind = [backdrop] + tones
        for (index, view) in effectRecord.behind.enumerated() {
            view.isUserInteractionEnabled = false
            fill(with: view, at: index)
        }
    }

    /// Makes the content show the colors of what is behind it.
    @nonobjc private final func show(_ vibrancy: VibrancyRecipe) {
        guard vibrancy != effectRecord.vibrancy else { return }
        effectRecord.vibrancy = vibrancy
        effectRecord.content.layer.filters = EffectFilters.vibrancy(vibrancy).map { [$0] }
    }
}

/// The layer filters and colors of the effects.
@MainActor private enum EffectFilters {
    /// A tone as a color of the space the pictures have, since a gray one's levels are spaced otherwise.
    static func color(_ tone: EffectTone) -> UIColor {
        let level = CGFloat(tone.white)
        return UIColor(red: level, green: level, blue: level, alpha: CGFloat(tone.alpha))
    }

    static func make(_ type: String, _ inputs: [String: Any]) -> CAFilter {
        let filter = CAFilter.filter(type: type)
        for (key, value) in inputs { filter.setValue(value, forKey: key) }
        return filter
    }

    /// A blur that is as strong at its edges as inside.
    static func blur(_ radius: Double) -> CAFilter {
        make("gaussianBlur", ["inputRadius": radius, "inputNormalizeEdges": true])
    }

    static func vibrancy(_ recipe: VibrancyRecipe) -> CAFilter? {
        func colors(_ gray: Double, _ veil: EffectVeil) -> [String: Any] {
            ["inputColor0": CGColor(srgbRed: CGFloat(gray), green: CGFloat(gray), blue: CGFloat(gray), alpha: 1),
             "inputColor1": CGColor(srgbRed: CGFloat(veil.red), green: CGFloat(veil.green), blue: CGFloat(veil.blue), alpha: CGFloat(veil.alpha))]
        }
        switch recipe {
        case .plain: return nil
        case .light(let gray, let veil): return make("vibrantLight", colors(gray, veil))
        case .dark(let gray, let veil): return make("vibrantDark", colors(gray, veil))
        case .matrix(let numbers):
            let matrix = numbers.map(Float.init).withUnsafeBytes {
                NSValue(bytes: $0.baseAddress!, objCType: "{CAColorMatrix=ffffffffffffffffffff}")
            }
            return make("vibrantColorMatrix", ["inputColorMatrix": matrix])
        }
    }
}
