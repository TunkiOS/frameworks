import Foundation
import CoreGraphics

/// The style a drop session asks for, in an object of its own that may outlive the session.
final class DropIndicatorStyle { var style = UIDropSessionProgressIndicatorStyle.default }

/// Shows how far the data of a drop has loaded, and lets the user call it off.
///
/// It appears when loading takes longer than a moment, unless the drop's session asks for no indicator, and goes when
/// the loading is over. How long that moment is, and what the card looks like, are our choice.
@MainActor final class DropProgress: NSObject {
    static let patience: TimeInterval = 0.5
    private static let interval: TimeInterval = 0.1

    private let progress: Progress
    private var card: UIView?
    private var isOver = false

    /// Watches the loading that a session has started.
    init(_ progress: Progress, of session: DropSessionObject) {
        self.progress = progress
        super.init()
        let indicator = session.indicator
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.patience) {
            MainActor.assumeIsolated {
                // The program may have let go of the session by now, so only its style is kept.
                guard indicator.style == .default else { return }
                self.update()
            }
        }
    }

    /// The data is there, or failed to load. Its progress may not say so.
    func finish() {
        isOver = true
        update()
    }

    private func update() {
        guard !isOver, !progress.isFinished, !progress.isCancelled else {
            card?.removeFromSuperview()
            card = nil
            return
        }
        if card == nil { show() }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.interval) { MainActor.assumeIsolated { self.update() } }
    }

    private func show() {
        guard let window = UIApplication.shared.keyWindow else { return }
        let size = CGSize(width: 270, height: 110)
        let made = UIView(frame: CGRect(x: window.bounds.midX - size.width / 2, y: window.bounds.midY - size.height / 2, width: size.width, height: size.height))
        made.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
        made.backgroundColor = .secondarySystemBackground
        made.layer.cornerRadius = 14
        let title = UILabel(frame: CGRect(x: 16, y: 14, width: size.width - 32, height: 22))
        title.text = "Loading\u{2026}"
        title.textAlignment = .center
        let bar = UIProgressView(frame: CGRect(x: 16, y: 48, width: size.width - 32, height: 4))
        bar.observedProgress = progress
        let cancel = UIButton(type: .system)
        cancel.setTitle("Cancel", for: .normal)
        cancel.frame = CGRect(x: 16, y: 64, width: size.width - 32, height: 36)
        cancel.addTarget(self, action: #selector(callOff), for: .primaryActionTriggered)
        for view in [title, bar, cancel] as [UIView] { made.addSubview(view) }
        window.addSubview(made)
        card = made
    }

    @objc private func callOff() {
        progress.cancel()
        update()
    }
}
