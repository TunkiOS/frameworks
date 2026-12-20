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
extension SKVideoNode {
    @objc(initWithAVPlayer:) init(avPlayer player: AVPlayer) { super.init() }
    @objc(initWithVideoFileNamed:) init(videoFileNamed videoFile: String) { super.init() }
    @objc(initWithFileNamed:) init(fileNamed videoFile: String) { super.init() }
    @objc(initWithVideoURL:) init(videoURL url: URL) { super.init() }
    @objc(initWithURL:) init(url: URL) { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    @objc(play) func play() {}
    @objc(pause) func pause() {}
    var size: CGSize = .zero
    var anchorPoint: CGPoint = .zero
    @objc(init) public required override init() { super.init() }
}
