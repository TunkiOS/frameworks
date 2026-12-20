import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAEAGLLayer {
    @nonobjc private let eagl = EAGLLayerState()

    /// Makes the layer.
    @objc override init() {
        super.init()
        isOpaque = true
    }

    /// Makes the copy a presentation layer is.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CAEAGLLayer {
            eagl.drawableProperties = other.eagl.drawableProperties
            eagl.presentsWithTransaction = other.eagl.presentsWithTransaction
        }
    }

    @objc var presentsWithTransaction: Bool {
        get { eagl.presentsWithTransaction }
        set { eagl.presentsWithTransaction = newValue }
    }

    /// How the drawable is made.
    @objc var drawableProperties: [String: Any]? {
        get { eagl.drawableProperties.map { Dictionary(uniqueKeysWithValues: $0.compactMap { pair in (pair.key as? String).map { ($0, pair.value) } }) } }
        set { eagl.drawableProperties = newValue }
    }
}
