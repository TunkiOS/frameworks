import Foundation
import QuartzCorePrivate

/// The settings of a layer host.
private final class HostState {
    var contextId: UInt32 = 0
    var inheritsSecurity = false
    var preservesFlip = false
    var resizesHostedContext = false
    var rendersAsynchronously = false
    var sequestered = false
    var gravity: String?

    func copy(from other: HostState) {
        contextId = other.contextId; inheritsSecurity = other.inheritsSecurity; preservesFlip = other.preservesFlip
        resizesHostedContext = other.resizesHostedContext; rendersAsynchronously = other.rendersAsynchronously
        sequestered = other.sequestered; gravity = other.gravity
    }
}

@objc @implementation
extension CALayerHost {
    @nonobjc private let host = HostState()

    /// Makes a host that shows no context.
    @objc override init() { super.init() }

    /// Makes the copy a presentation layer is.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CALayerHost { host.copy(from: other.host) }
    }

    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The id of the context shown.
    @objc var contextId: UInt32 { get { host.contextId } set { host.contextId = newValue } }
    /// Whether the layer takes the security of the context it shows.
    @objc var inheritsSecurity: Bool { get { host.inheritsSecurity } set { host.inheritsSecurity = newValue } }
    /// Whether the shown layers keep their flip.
    @objc var preservesFlip: Bool { get { host.preservesFlip } set { host.preservesFlip = newValue } }
    /// Whether the shown context is resized with the layer.
    @objc var resizesHostedContext: Bool { get { host.resizesHostedContext } set { host.resizesHostedContext = newValue } }
    /// Whether the shown layers are drawn off the main thread.
    @objc var rendersAsynchronously: Bool { get { host.rendersAsynchronously } set { host.rendersAsynchronously = newValue } }
    /// Whether the layer is kept apart from capture.
    @objc var sequestered: Bool { get { host.sequestered } set { host.sequestered = newValue } }
    /// How the shown context is placed in the layer.
    @objc var hostedContextGravity: String? { get { host.gravity } set { host.gravity = newValue } }
    /// A token for the host; none.
    @objc var hostingToken: Any? { nil }
}
