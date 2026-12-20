import Foundation
import QuartzCorePrivate

@objc @implementation
extension CATransformLayer {
    /// Makes a transform layer.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is; the layer has no values of its own to bring.
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
    }
}
