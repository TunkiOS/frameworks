import Foundation
import QuartzCorePrivate

@objc @implementation
extension CATransformLayer {
    /// Makes a transform layer.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is; the layer has no values of its own to bring.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
    }
}
