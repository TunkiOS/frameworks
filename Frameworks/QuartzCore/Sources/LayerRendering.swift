import CoreGraphics
import Foundation

@objc(CALayerRendering) @implementation
extension CALayer {
    /// Draws the layer's model values, and its sublayers', into the context.
    @objc(renderInContext:) func render(in ctx: CGContext) {
        LayerRenderer(context: ctx) { layer, _ in layer }.render(self)
    }

    /// Draws the tree as presented at a time: running animations applied, and
    /// the copies a replicator makes delayed by its instance delay.
    @objc(_compatRenderPresentationInContext:atTime:) func _compatRenderPresentation(in ctx: CGContext, atTime time: CFTimeInterval) {
        LayerRenderer(context: ctx) { layer, delay in layer.presentation(atMediaTime: time - delay) ?? layer }.render(self)
    }
}
