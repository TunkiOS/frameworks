import Foundation
import QuartzCorePrivate

@objc @implementation
extension CABasicAnimation {
    /// Makes an animation with the default settings.
    @objc override init() { super.init() }

    /// Makes the animation from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Where the animation starts.
    @objc var fromValue: Any? {
        get { state.fromValue }
        set { state.fromValue = newValue }
    }

    /// Where the animation ends.
    @objc var toValue: Any? {
        get { state.toValue }
        set { state.toValue = newValue }
    }

    /// How far the animation goes from its start, or back from its end.
    @objc var byValue: Any? {
        get { state.byValue }
        set { state.byValue = newValue }
    }
}
