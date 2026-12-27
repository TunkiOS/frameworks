import UIKitPrivate
import Foundation
import CoreGraphics

/// A content configuration as a cell keeps it: a Swift value, or an Objective-C object.
enum StoredContent {
    case swift(any UIContentConfiguration)
    case objc(any __UIContentConfiguration)

    /// The configuration adjusted for a state.
    @MainActor func updated(for state: any UIConfigurationState, objcState: __UIViewConfigurationState) -> StoredContent {
        switch self {
        case .swift(let value): return .swift(value.updated(for: state))
        case .objc(let object): return .objc(object.updatedConfiguration(for: objcState))
        }
    }

    /// A new view showing the configuration.
    @MainActor func makeView() -> UIView {
        switch self {
        case .swift(let value): return value.makeContentView()
        case .objc(let object): return object.makeContentView()
        }
    }

    /// Shows the configuration in a view, when the view can show it.
    @MainActor func show(in view: UIView) -> Bool {
        switch self {
        case .swift(let value):
            guard let content = view as? any UIView & UIContentView, content.supports(value) else { return false }
            content.configuration = value
            return true
        case .objc(let object):
            guard let content = view as? any UIView & __UIContentView else { return false }
            let supported = content.__supportsConfiguration?(object) ?? (type(of: content.__configuration) == type(of: object))
            guard supported else { return false }
            content.__configuration = object
            return true
        }
    }

    /// The configuration as Swift sees it; an Objective-C one only when it is list content.
    var swiftValue: (any UIContentConfiguration)? {
        switch self {
        case .swift(let value): return value
        case .objc(let object): return (object as? __UIListContentConfiguration)?.swiftValue
        }
    }

    /// The configuration as Objective-C sees it; a Swift one only when it is list content.
    var objcValue: (any __UIContentConfiguration)? {
        switch self {
        case .swift(let value): return (value as? UIListContentConfiguration).map(__UIListContentConfiguration.make)
        case .objc(let object): return object
        }
    }

    /// How a configuration given in Swift is kept.
    static func from(swift value: (any UIContentConfiguration)?) -> StoredContent? {
        value.map { StoredContent.swift($0) }
    }

    /// How a configuration given in Objective-C is kept: list content as its Swift value.
    static func from(objc object: (any __UIContentConfiguration)?) -> StoredContent? {
        guard let object else { return nil }
        if let list = object as? __UIListContentConfiguration { return .swift(list.swiftValue) }
        return .objc(object.copy() as! any __UIContentConfiguration)
    }
}

/// What a cell or a header or footer view keeps for its configurations.
final class ConfigurationRecord {
    /// The content as last set, which state updates start from.
    var baseContent: StoredContent?
    /// The content as shown.
    var content: StoredContent?
    /// The background as last set.
    var baseBackground: UIBackgroundConfiguration?
    /// The background as shown.
    var background: UIBackgroundConfiguration?
    var automaticContent = true
    var automaticBackground = true
    /// Whether an update waits for the next layout; the first layout always updates.
    var needsUpdate = true
    /// The update handler, Swift's or Objective-C's wrapped.
    var handler: ((UIView, any UIConfigurationState, __UIViewConfigurationState) -> Void)?
    /// The handler as it was set, to give back.
    var handlerObject: Any?
    /// The view showing the background configuration.
    var backgroundHost: BackgroundView?
}

/// A view that shows content and background configurations in place of its content view.
@MainActor protocol ConfigurationHost: UIView {
    var configurationRecord: ConfigurationRecord { get }
    /// The content view, which a content configuration's view replaces.
    var hostedContentView: UIView { get set }
    /// The current state, in Swift and in Objective-C.
    func hostState() -> (any UIConfigurationState, __UIViewConfigurationState)
}

extension ConfigurationHost {
    /// Keeps a new content configuration and shows it, in the content view when it can show it,
    /// else in a new view put in its place; nil puts back an empty content view.
    func setContent(_ content: StoredContent?) {
        let record = configurationRecord
        record.baseContent = content
        record.content = content
        if let content {
            if !content.show(in: hostedContentView) { replaceContentView(with: content.makeView()) }
        } else {
            replaceContentView(with: UIView(frame: bounds))
        }
        setNeedsUpdate()
        (self as? UICollectionViewCell)?.contentChanged()
    }

    /// Puts a view in place of the content view, filling the bounds.
    func replaceContentView(with view: UIView) {
        let old = hostedContentView
        guard old !== view else { return }
        view.frame = old.frame == .zero ? CGRect(origin: .zero, size: bounds.size) : old.frame
        if let index = subviews.firstIndex(where: { $0 === old }) {
            insertSubview(view, at: index)
        } else {
            addSubview(view)
        }
        old.removeFromSuperview()
        hostedContentView = view
        setNeedsLayout()
    }

    /// Asks for an update before the next layout.
    func setNeedsUpdate() {
        configurationRecord.needsUpdate = true
        setNeedsLayout()
    }

    /// What `updateConfigurationUsingState:` does by default: updates the content and background
    /// from the values last set, when they update automatically, then calls the handler.
    func runDefaultUpdate(_ state: any UIConfigurationState, _ objcState: __UIViewConfigurationState) {
        let record = configurationRecord
        if record.automaticContent, let base = record.baseContent {
            let updated = base.updated(for: state, objcState: objcState)
            record.content = updated
            if !updated.show(in: hostedContentView) { replaceContentView(with: updated.makeView()) }
        }
        if record.automaticBackground, let base = record.baseBackground {
            record.background = base.updated(for: state)
            layOutBackground()
        }
        record.handler?(self, state, objcState)
    }

    /// Keeps a new background configuration, or takes it away.
    func setBackground(_ background: UIBackgroundConfiguration?) {
        let record = configurationRecord
        record.baseBackground = background
        record.background = background
        if background == nil {
            record.backgroundHost?.removeFromSuperview()
            record.backgroundHost = nil
        }
        layOutBackground()
        setNeedsUpdate()
    }

    /// Shows the background configuration in a view at the back.
    func layOutBackground() {
        let record = configurationRecord
        guard let background = record.background else { return }
        let host = record.backgroundHost ?? BackgroundView(frame: .zero)
        record.backgroundHost = host
        if host.superview !== self || subviews.first !== host { insertSubview(host, at: 0) }
        host.show(background._object, in: self, radius: background.cornerRadius)
    }

    /// Runs a waiting update; the cells' `layoutSubviews` call it first.
    func takeWaitingUpdate(_ run: () -> Void) {
        guard configurationRecord.needsUpdate else { return }
        configurationRecord.needsUpdate = false
        run()
    }
}
