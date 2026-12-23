import Foundation
import CoreGraphics
import UIKitPrivate

// An effect view: nothing here samples what is behind a view, so a blur
// shows as the flat layer the system lays over its blurred backdrop, a color
// effect as its color, and glass and vibrancy as nothing. The content view
// always fills the effect view.

/// What an effect view holds besides the view's own state.
final class VisualEffectViewRecord {
    var effect: UIVisualEffect?
    /// The flat layer between what is behind and the content.
    let overlay = UIView()
    let content = UIView()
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
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpEffectViews()
    }

    /// An effect view read from an archive: its effect, and the content
    /// view's subviews.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(frame: .zero)
        setUpEffectViews()
        effect = coder.decodeObject(of: UIVisualEffect.self, forKey: "UIVisualEffectViewEffect")
        if let content = coder.decodeObject(of: UIView.self, forKey: "UIVisualEffectViewContentView") {
            for view in content.subviews { effectRecord.content.addSubview(view) }
        }
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        if let effect = effectRecord.effect { coder.encode(effect, forKey: "UIVisualEffectViewEffect") }
    }

    /// The view to add subviews to.
    @objc var contentView: UIView { effectRecord.content }

    /// The effect shown, kept as a copy.
    @objc var effect: UIVisualEffect? {
        get { effectRecord.effect }
        set {
            effectRecord.effect = newValue?.copy() as? UIVisualEffect
            applyEffect()
        }
    }

    @nonobjc private final func setUpEffectViews() {
        for view in [effectRecord.overlay, effectRecord.content] {
            view.frame = CGRect(origin: .zero, size: bounds.size)
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            addSubview(view)
        }
        effectRecord.overlay.isUserInteractionEnabled = false
        effectRecord.overlay.isHidden = true
    }

    /// Shows the effect as far as it can be drawn here.
    @nonobjc private final func applyEffect() {
        let overlay = effectRecord.overlay
        overlay.isHidden = true
        overlay.backgroundColor = nil
        effectRecord.content.backgroundColor = nil
        switch effectRecord.effect {
        case let blur as UIBlurEffect:
            if let tone = VisualEffectStyles.overlay(blur.blurStyle) {
                overlay.backgroundColor = UIColor(white: CGFloat(tone.white), alpha: CGFloat(tone.alpha))
                overlay.isHidden = false
            }
        case let color as UIColorEffect:
            // QUIRK: a color effect colors the content view; observed on Mac
            // Catalyst 27.0, pinned by runVisualEffectTests.
            effectRecord.content.backgroundColor = color.color
        default:
            break
        }
    }
}
