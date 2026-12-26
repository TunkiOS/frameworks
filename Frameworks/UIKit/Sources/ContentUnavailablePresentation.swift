import Foundation
import CoreGraphics

// A controller's content-unavailable configuration on screen: its content view over everything else in the
// controller's view, as large as that.

/// A configuration to show over a controller's view, whichever language gave it.
protocol UnavailableContent {
    /// A new view showing the configuration.
    @MainActor func makeView() -> UIView
    /// Shows the configuration in a view, when the view can show it.
    @MainActor func show(in view: UIView) -> Bool
}

/// A configuration given in Objective-C.
struct ObjectiveCUnavailableContent: UnavailableContent {
    let configuration: any __UIContentConfiguration

    func makeView() -> UIView { configuration.makeContentView() }

    func show(in view: UIView) -> Bool {
        guard let content = view as? any UIView & __UIContentView else { return false }
        let supported = content.__supportsConfiguration?(configuration) ?? (type(of: content.__configuration) == type(of: configuration))
        if supported { content.__configuration = configuration }
        return supported
    }
}

/// Holds the content view over a controller's own views.
final class UnavailableContentHost: UIView {
    private(set) var content: UIView

    init(_ content: UIView, frame: CGRect) {
        self.content = content
        super.init(frame: frame)
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        fill()
    }

    required init?(coder: NSCoder) { nil }

    /// Shows another configuration, in the same content view when that can show it.
    func show(_ stored: any UnavailableContent) {
        guard !stored.show(in: content) else { return }
        content.removeFromSuperview()
        content = stored.makeView()
        fill()
    }

    private func fill() {
        content.frame = CGRect(origin: .zero, size: bounds.size)
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(content)
    }
}

/// What a controller remembers of its content-unavailable configuration.
final class UnavailableContentRecord {
    var host: UnavailableContentHost?
    /// Whether the configuration waits to be updated; a new controller's does.
    var needsUpdate = true
    /// Whether the Swift property is being set, which shows its value itself.
    var isSetting = false
}

private nonisolated(unsafe) var unavailableContentKey: UInt8 = 0

extension UIViewController {
    @nonobjc private var unavailableContent: UnavailableContentRecord {
        if let found = objc_getAssociatedObject(self, &unavailableContentKey) as? UnavailableContentRecord { return found }
        let made = UnavailableContentRecord()
        objc_setAssociatedObject(self, &unavailableContentKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// Whether the Swift property is being set.
    @nonobjc var isSettingUnavailableContent: Bool {
        get { unavailableContent.isSetting }
        set { unavailableContent.isSetting = newValue }
    }

    /// Shows a configuration given in Objective-C; called by its setter (UIViewController+Preferences.m).
    @objc(_compatShowContentUnavailable:) func _compatShowContentUnavailable(_ configuration: (any __UIContentConfiguration)?) {
        guard !unavailableContent.isSetting else { return }
        showUnavailableContent(configuration.map(ObjectiveCUnavailableContent.init))
    }

    /// Shows a configuration over the controller's view, or takes the one shown away.
    ///
    /// QUIRK: setting one loads the controller's view, and its content view is there at once, to be used again for
    /// the next configuration it supports. Observed on Mac Catalyst 27.0 with a content view that logs where it is,
    /// pinned by runContentUnavailablePresentationTests. The system leaves the view that holds it out of `subviews`;
    /// here it is the last of them.
    @nonobjc func showUnavailableContent(_ content: (any UnavailableContent)?) {
        let record = unavailableContent
        guard let content else {
            record.host?.removeFromSuperview()
            record.host = nil
            return
        }
        if let host = record.host {
            host.show(content)
        } else if let view = self.view {
            record.host = UnavailableContentHost(content.makeView(), frame: view.bounds)
        }
        placeUnavailableContent()
    }

    /// Keeps the content over the views the program adds, and where a scrolled view shows it.
    @nonobjc func placeUnavailableContent() {
        guard let host = (objc_getAssociatedObject(self, &unavailableContentKey) as? UnavailableContentRecord)?.host, let view = viewIfLoaded else { return }
        if view.subviews.last !== host { view.addSubview(host) }
        if host.frame != view.bounds { host.frame = view.bounds }
    }

    /// Has the configuration updated before the next layout; called by `setNeedsUpdateContentUnavailableConfiguration`.
    @objc(_compatSetNeedsContentUnavailableUpdate) func _compatSetNeedsContentUnavailableUpdate() { unavailableContent.needsUpdate = true }

    /// Runs the update that waits.
    ///
    /// QUIRK: a new controller updates once as it appears, after `viewWillAppear:`, or as its view is laid out before
    /// that; later only when asked to, not for new traits or a new search text. Observed on Mac Catalyst 27.0 by
    /// logging the calls, pinned by runContentUnavailablePresentationTests.
    @nonobjc func updateUnavailableContentIfNeeded() {
        guard unavailableContent.needsUpdate else { return }
        unavailableContent.needsUpdate = false
        perform(NSSelectorFromString("_compatUpdateContentUnavailable"))
    }

    /// The search text a content-unavailable state carries: that of the search controller in the navigation item, empty
    /// without text; nil without a search controller.
    @objc(_compatUnavailableSearchText) var _compatUnavailableSearchText: String? {
        navigationItem.searchController.map { $0.searchBar.text ?? "" }
    }
}
