import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKRenderer {
    @objc(rendererWithDevice:) convenience init(device: any MTLDevice) { self.init() }
    @objc(renderWithViewport:commandBuffer:renderPassDescriptor:) func render(withViewport viewport: CGRect, commandBuffer: any MTLCommandBuffer, renderPassDescriptor: MTLRenderPassDescriptor) {}
    @objc(renderWithViewport:renderCommandEncoder:renderPassDescriptor:commandQueue:) func render(withViewport viewport: CGRect, renderCommandEncoder: any MTLRenderCommandEncoder, renderPassDescriptor: MTLRenderPassDescriptor, commandQueue: any MTLCommandQueue) {}
    @objc(updateAtTime:) func update(atTime currentTime: TimeInterval) {}
    var scene: SKScene? = nil
    var ignoresSiblingOrder: Bool = false
    var shouldCullNonVisibleNodes: Bool = false
    var showsDrawCount: Bool = false
    var showsNodeCount: Bool = false
    var showsQuadCount: Bool = false
    var showsPhysics: Bool = false
    var showsFields: Bool = false
    @objc(init) public required override init() { super.init() }
}
