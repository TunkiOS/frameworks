import Foundation
import CoreGraphics

// Views that leave or come in at the side when bars and columns change. The change itself happens at once, as programs
// and the layout see it; what moves is what is drawn.

extension UIView {
    /// How long bars, sidebars and columns take to slide, in seconds.
    @nonobjc static let slideDuration: TimeInterval = 0.3

    /// Shows a picture of the view moving away while the view itself goes.
    @nonobjc func slideOutPicture(by offset: CGPoint, duration: TimeInterval = UIView.slideDuration) {
        guard UIView.areAnimationsEnabled, window != nil, !isHidden, let holder = superview, let picture = snapshotView(afterScreenUpdates: false) else { return }
        UIView.performWithoutAnimation {
            picture.frame = frame
            picture.isUserInteractionEnabled = false
            holder.insertSubview(picture, aboveSubview: self)
        }
        UIView.animate(withDuration: duration) {
            picture.frame.origin.x += offset.x
            picture.frame.origin.y += offset.y
        } completion: { _ in picture.removeFromSuperview() }
    }

    /// Brings the view, which is in its place already, in from an offset.
    @nonobjc func slideIn(from offset: CGPoint, duration: TimeInterval = UIView.slideDuration) {
        guard UIView.areAnimationsEnabled, window != nil else { return }
        UIView.performWithoutAnimation { transform = CGAffineTransform(translationX: offset.x, y: offset.y) }
        UIView.animate(withDuration: duration, delay: 0, options: .allowUserInteraction, animations: { self.transform = .identity }, completion: nil)
    }
}
