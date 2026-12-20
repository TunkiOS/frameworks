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
extension SKAudioNode {
    @objc(initWithAVAudioNode:) init(avAudioNode node: AVAudioNode?) { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    @objc(initWithFileNamed:) convenience init(fileNamed name: String) { self.init() }
    @objc(initWithURL:) convenience init(url: URL) { self.init() }
    var avAudioNode: AVAudioNode? = nil
    var autoplayLooped: Bool = false
    @nonobjc private var _isPositional: Bool = false
    @objc(positional) var isPositional: Bool { @objc(isPositional) get { _isPositional } @objc(setPositional:) set { _isPositional = newValue } }
    @objc(init) public required override init() { super.init() }
}
