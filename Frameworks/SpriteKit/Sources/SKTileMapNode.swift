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
extension SKTileMapNode {
    @objc(initWithTileSet:columns:rows:tileSize:) init(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize) { super.init() }
    @objc(initWithTileSet:columns:rows:tileSize:fillWithTileGroup:) init(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize, fillWith tileGroup: SKTileGroup) { super.init() }
    @objc(initWithTileSet:columns:rows:tileSize:tileGroupLayout:) init(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize, tileGroupLayout: [SKTileGroup]) { super.init() }
    var numberOfColumns: UInt = 0
    var numberOfRows: UInt = 0
    var tileSize: CGSize = .zero
    var mapSize: CGSize { .zero }
    var tileSet: SKTileSet = SKTileSet()
    var colorBlendFactor: CGFloat = 0
    var color: SKColor = SKColor.clear
    var blendMode: SKBlendMode = SKBlendMode(rawValue: 0)!
    var anchorPoint: CGPoint = .zero
    var shader: SKShader? = nil
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { nil }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) {}
    var lightingBitMask: UInt32 = 0
    var enableAutomapping: Bool = false
    @objc(fillWithTileGroup:) func fill(with tileGroup: SKTileGroup?) {}
    @objc(tileDefinitionAtColumn:row:) func tileDefinition(atColumn column: UInt, row: UInt) -> SKTileDefinition? { nil }
    @objc(tileGroupAtColumn:row:) func tileGroup(atColumn column: UInt, row: UInt) -> SKTileGroup? { nil }
    @objc(setTileGroup:forColumn:row:) func setTileGroup(_ tileGroup: SKTileGroup?, forColumn column: UInt, row: UInt) {}
    @objc(setTileGroup:andTileDefinition:forColumn:row:) func setTileGroup(_ tileGroup: SKTileGroup, andTileDefinition tileDefinition: SKTileDefinition, forColumn column: UInt, row: UInt) {}
    @objc(tileColumnIndexFromPosition:) func tileColumnIndex(fromPosition position: CGPoint) -> UInt { 0 }
    @objc(tileRowIndexFromPosition:) func tileRowIndex(fromPosition position: CGPoint) -> UInt { 0 }
    @objc(centerOfTileAtColumn:row:) func centerOfTile(atColumn column: UInt, row: UInt) -> CGPoint { .zero }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
