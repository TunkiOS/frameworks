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
extension SKLabelNode {
    @objc(labelNodeWithText:) convenience init(text: String?) { self.init() }
    @objc(labelNodeWithAttributedText:) convenience init(attributedText: NSAttributedString?) { self.init() }
    @objc(initWithFontNamed:) init(fontNamed fontName: String?) { super.init() }
    var verticalAlignmentMode: SKLabelVerticalAlignmentMode = SKLabelVerticalAlignmentMode(rawValue: 0)!
    var horizontalAlignmentMode: SKLabelHorizontalAlignmentMode = SKLabelHorizontalAlignmentMode(rawValue: 0)!
    var numberOfLines: Int = 0
    var lineBreakMode: NSLineBreakMode = .byWordWrapping
    var preferredMaxLayoutWidth: CGFloat = 0
    var fontName: String? = nil
    var text: String? = nil
    var attributedText: NSAttributedString? = nil
    var fontSize: CGFloat = 0
    var fontColor: SKColor? = nil
    var colorBlendFactor: CGFloat = 0
    var color: SKColor? = nil
    var blendMode: SKBlendMode = SKBlendMode(rawValue: 0)!
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
