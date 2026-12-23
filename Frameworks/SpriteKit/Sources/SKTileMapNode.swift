import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import SpriteScene
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKTileMapNode {
    @nonobjc final fileprivate var tileSetValue: SKTileSet = SKTileSet()
    @nonobjc final fileprivate var columnCount: Int = 0
    @nonobjc final fileprivate var rowCount: Int = 0
    @nonobjc final fileprivate var tileSizeValue: CGSize = .zero
    /// The group set for each cell, row by row from the bottom.
    @nonobjc final fileprivate var cellGroups: [SKTileGroup?] = []
    /// The definition each cell shows.
    @nonobjc final fileprivate var cellDefinitions: [SKTileDefinition?] = []
    /// Cells whose definition was chosen by the caller, which automapping leaves alone.
    @nonobjc final fileprivate var explicitCells: Set<Int> = []
    /// The engine id of each definition the map has drawn, and the definitions in id order.
    @nonobjc final fileprivate var definitionIDs: [ObjectIdentifier: UInt32] = [:]
    @nonobjc final fileprivate var knownDefinitions: [SKTileDefinition] = []
    @nonobjc final fileprivate var colorValue: SKColor = SKColor.white
    @nonobjc final fileprivate var colorBlendValue: CGFloat = 0
    @nonobjc final fileprivate var blendModeValue: Int = 0
    @nonobjc final fileprivate var automappingEnabled = false
    @nonobjc final fileprivate var shaderReference: SKShader?
    @nonobjc final fileprivate var lightingBits: UInt32 = 0
    /// Makes an empty map of the given columns and rows.
    @objc(initWithTileSet:columns:rows:tileSize:) init(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize) {
        super.init()
        setUp(tileSet: tileSet, columns: columns, rows: rows, tileSize: tileSize)
    }
    /// Makes a map with every cell set to the group.
    @objc(initWithTileSet:columns:rows:tileSize:fillWithTileGroup:) init(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize, fillWith tileGroup: SKTileGroup) {
        super.init()
        setUp(tileSet: tileSet, columns: columns, rows: rows, tileSize: tileSize)
        fill(with: tileGroup)
    }
    /// Makes a map from groups listed row by row, starting with the top row.
    @objc(initWithTileSet:columns:rows:tileSize:tileGroupLayout:) init(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize, tileGroupLayout: [SKTileGroup]) {
        super.init()
        setUp(tileSet: tileSet, columns: columns, rows: rows, tileSize: tileSize)
        // The layout runs row by row, starting with the top row.
        for (offset, group) in tileGroupLayout.enumerated() where offset < cellGroups.count && columnCount > 0 {
            let row = rowCount - 1 - offset / columnCount, column = offset % columnCount
            cellGroups[row * columnCount + column] = group.rules.isEmpty ? nil : group
        }
        resolveAll()
    }
    /// The number of columns; changing it keeps the cells that still fit.
    var numberOfColumns: UInt {
        get { UInt(columnCount) }
        set { resize(columns: Int(clamping: newValue), rows: rowCount) }
    }
    /// The number of rows; changing it keeps the cells that still fit.
    var numberOfRows: UInt {
        get { UInt(rowCount) }
        set { resize(columns: columnCount, rows: Int(clamping: newValue)) }
    }
    /// The size of a cell, in points.
    var tileSize: CGSize {
        get { tileSizeValue }
        set { tileSizeValue = newValue; rebuild() }
    }
    /// The size of the whole map, in points.
    var mapSize: CGSize { columnCount > 0 && rowCount > 0 ? CGSize(engineMap.size) : .zero }
    /// The tile set whose groups the map uses; its type picks the cell layout.
    var tileSet: SKTileSet {
        get { tileSetValue }
        set { tileSetValue = newValue; rebuild() }
    }
    /// How far the color tints the tiles, from 0 to 1.
    var colorBlendFactor: CGFloat {
        get { colorBlendValue }
        set { colorBlendValue = min(max(newValue, 0), 1); applyColor() }
    }
    /// The color that tints the tiles.
    var color: SKColor {
        get { colorValue }
        set { colorValue = newValue; applyColor() }
    }
    /// How the tiles blend with what is behind them.
    var blendMode: SKBlendMode {
        get { SKBlendMode(rawValue: blendModeValue)! }
        set {
            blendModeValue = newValue.rawValue
            switch newValue.rawValue {
            case 1: engineMap.blendMode = .add
            case 3: engineMap.blendMode = .multiply
            case 5: engineMap.blendMode = .screen
            case 6: engineMap.blendMode = .replace
            default: engineMap.blendMode = .alpha
            }
        }
    }
    /// The point of the map that sits at the node's position, in unit coordinates.
    var anchorPoint: CGPoint { get { CGPoint(engineMap.anchorPoint) } set { engineMap.anchorPoint = newValue.vector } }
    /// A custom shader for the map; kept, but not yet drawn.
    var shader: SKShader? { get { shaderReference } set { shaderReference = newValue } }
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { _attributeValues[key] }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) { _attributeValues[key] = value }
    /// The lights that affect the map; kept, but not yet used.
    var lightingBitMask: UInt32 { get { lightingBits } set { lightingBits = newValue } }
    /// Whether setting a group chooses its definition by the neighbouring cells.
    var enableAutomapping: Bool {
        get { automappingEnabled }
        set {
            guard newValue != automappingEnabled else { return }
            automappingEnabled = newValue
            if newValue { resolveAll() }
        }
    }
    /// Sets every cell to the group, or empties them when it is nil.
    @objc(fillWithTileGroup:) func fill(with tileGroup: SKTileGroup?) {
        let group = (tileGroup?.rules.isEmpty ?? true) ? nil : tileGroup
        for index in cellGroups.indices { cellGroups[index] = group }
        explicitCells = []
        resolveAll()
    }
    /// The definition shown in a cell, if any.
    @objc(tileDefinitionAtColumn:row:) func tileDefinition(atColumn column: UInt, row: UInt) -> SKTileDefinition? {
        index(column: column, row: row).flatMap { cellDefinitions[$0] }
    }
    /// The group set in a cell, if any.
    @objc(tileGroupAtColumn:row:) func tileGroup(atColumn column: UInt, row: UInt) -> SKTileGroup? {
        index(column: column, row: row).flatMap { cellGroups[$0] }
    }
    /// Sets a cell's group and chooses its definition; nil empties the cell.
    @objc(setTileGroup:forColumn:row:) func setTileGroup(_ tileGroup: SKTileGroup?, forColumn column: UInt, row: UInt) {
        guard let cell = index(column: column, row: row) else { return }
        explicitCells.remove(cell)
        cellGroups[cell] = (tileGroup?.rules.isEmpty ?? true) ? nil : tileGroup
        resolve(cell)
        if automappingEnabled { refreshNeighbours(of: cell) }
    }
    /// Sets a cell's group and the definition it shows.
    @objc(setTileGroup:andTileDefinition:forColumn:row:) func setTileGroup(_ tileGroup: SKTileGroup, andTileDefinition tileDefinition: SKTileDefinition, forColumn column: UInt, row: UInt) {
        guard let cell = index(column: column, row: row) else { return }
        explicitCells.insert(cell)
        cellGroups[cell] = tileGroup
        cellDefinitions[cell] = tileDefinition
        show(cell)
        if automappingEnabled { refreshNeighbours(of: cell) }
    }
    /// The column under a point in the map's space; the nearest edge column for a point outside.
    @objc(tileColumnIndexFromPosition:) func tileColumnIndex(fromPosition position: CGPoint) -> UInt { UInt(coordinates(at: position).column) }
    /// The row under a point in the map's space; the nearest edge row for a point outside.
    @objc(tileRowIndexFromPosition:) func tileRowIndex(fromPosition position: CGPoint) -> UInt { UInt(coordinates(at: position).row) }
    /// The center of a cell, in the map's space.
    @objc(centerOfTileAtColumn:row:) func centerOfTile(atColumn column: UInt, row: UInt) -> CGPoint {
        guard columnCount > 0, rowCount > 0 else { return .zero }
        return CGPoint(engineMap.centerOfTile(column: min(Int(clamping: column), columnCount - 1), row: min(Int(clamping: row), rowCount - 1)))
    }
    @objc(init) public required override init() {
        super.init()
        setUp(tileSet: SKTileSet(), columns: 0, rows: 0, tileSize: .zero)
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKTileMapNode {
    /// The engine map that draws the cells.
    @nonobjc final fileprivate var engineMap: SpriteGraph.TileMap { engineNode as! SpriteGraph.TileMap }

    @nonobjc final fileprivate func setUp(tileSet: SKTileSet, columns: UInt, rows: UInt, tileSize: CGSize) {
        tileSetValue = tileSet
        var columns = Int(clamping: columns), rows = Int(clamping: rows)
        // Very large maps are cut down rather than run out of memory.
        if columns > 0, rows > 0, columns > (1 << 24) / rows { columns = 1; rows = 1 }
        columnCount = columns
        rowCount = rows
        tileSizeValue = tileSize
        cellGroups = Array(repeating: nil, count: columns * rows)
        cellDefinitions = Array(repeating: nil, count: columns * rows)
        let map = makeEngineMap()
        map.retainedOwner = self
        engineNode = map
    }

    @nonobjc final fileprivate func index(column: UInt, row: UInt) -> Int? {
        guard column < UInt(columnCount), row < UInt(rowCount) else { return nil }
        return Int(row) * columnCount + Int(column)
    }

    /// The engine id of a definition, giving it one if it is new. Returns whether it was new.
    @nonobjc final fileprivate func id(of definition: SKTileDefinition) -> (id: UInt32, isNew: Bool) {
        if let known = definitionIDs[ObjectIdentifier(definition)] { return (known, false) }
        let id = UInt32(knownDefinitions.count)
        definitionIDs[ObjectIdentifier(definition)] = id
        knownDefinitions.append(definition)
        return (id, true)
    }

    @nonobjc final fileprivate func tile(for definition: SKTileDefinition, id: UInt32) -> Tile {
        Tile(id: id, quarterTurns: Int(definition.rotation.rawValue), flipHorizontally: definition.flipHorizontally, flipVertically: definition.flipVertically)
    }

    /// What the engine map is built from: the known definitions as a tile set, the size and layout, and every cell.
    @nonobjc final fileprivate func engineParts() -> (tileSet: TileSet, columns: Int, rows: Int, tileSize: Vector2, layout: SpriteGraph.TileMap.Layout, cells: [Tile?]) {
        var textures: [UInt32: Texture] = [:]
        var animations: [UInt32: TileAnimation] = [:]
        var sizes: [UInt32: Vector2] = [:]
        let tileSize = tileSizeValue.vector
        for (offset, definition) in knownDefinitions.enumerated() {
            let id = UInt32(offset)
            let frames = definition.textures.map { $0.engineTexture }
            textures[id] = frames.first ?? Texture.none
            if frames.count > 1, definition.timePerFrame > 0, let animation = TileAnimation(textures: frames, timePerFrame: .seconds(Double(definition.timePerFrame))) {
                animations[id] = animation
            }
            let size = definition.size.vector
            if size.x > 0, size.y > 0, size != tileSize { sizes[id] = size }
        }
        let layout: SpriteGraph.TileMap.Layout
        switch tileSetValue.type.rawValue {
        case 1: layout = .isometric
        case 2: layout = .hexagonalFlat
        case 3: layout = .hexagonalPointy
        default: layout = .grid
        }
        let drawnSize = tileSize.x > 0 && tileSize.y > 0 ? tileSize : Vector2(1, 1)
        var cells = [Tile?](repeating: nil, count: columnCount * rowCount)
        for cell in cellDefinitions.indices {
            guard let definition = cellDefinitions[cell], let known = definitionIDs[ObjectIdentifier(definition)] else { continue }
            cells[cell] = tile(for: definition, id: known)
        }
        return (TileSet(textures: textures, animations: animations, sizes: sizes), max(columnCount, 1), max(rowCount, 1), drawnSize, layout, cells)
    }

    /// A new engine map holding the known definitions and every cell.
    @nonobjc final fileprivate func makeEngineMap() -> SpriteGraph.TileMap {
        let parts = engineParts()
        let map = SpriteGraph.TileMap(tileSet: parts.tileSet, columns: parts.columns, rows: parts.rows, tileSize: parts.tileSize, layout: parts.layout)
        map.reconfigure(tileSet: parts.tileSet, columns: parts.columns, rows: parts.rows, tileSize: parts.tileSize, layout: parts.layout, cells: parts.cells)
        return map
    }

    /// Updates the engine map in place, so the node keeps its place in the tree, its actions and its children.
    @nonobjc final fileprivate func rebuild() {
        let parts = engineParts()
        engineMap.reconfigure(tileSet: parts.tileSet, columns: parts.columns, rows: parts.rows, tileSize: parts.tileSize, layout: parts.layout, cells: parts.cells)
    }

    /// Keeps the cells that still fit when the map changes size.
    @nonobjc final fileprivate func resize(columns: Int, rows: Int) {
        guard columns >= 0, rows >= 0, columns == 0 || rows <= (1 << 24) / columns else { return }
        var groups = [SKTileGroup?](repeating: nil, count: columns * rows)
        var definitions = [SKTileDefinition?](repeating: nil, count: columns * rows)
        var explicit = Set<Int>()
        for row in 0..<min(rows, rowCount) {
            for column in 0..<min(columns, columnCount) {
                let old = row * columnCount + column, new = row * columns + column
                groups[new] = cellGroups[old]
                definitions[new] = cellDefinitions[old]
                if explicitCells.contains(old) { explicit.insert(new) }
            }
        }
        columnCount = columns
        rowCount = rows
        cellGroups = groups
        cellDefinitions = definitions
        explicitCells = explicit
        rebuild()
    }

    @nonobjc final fileprivate func applyColor() {
        let mix = Float(colorBlendValue), tint = colorValue.engine
        engineMap.color = Color(red: 1 + (tint.red - 1) * mix, green: 1 + (tint.green - 1) * mix, blue: 1 + (tint.blue - 1) * mix, alpha: 1)
    }

    /// The definition the group gives a cell, from the rule its neighbours select when automapping is on.
    @nonobjc final fileprivate func definition(of group: SKTileGroup, cell: Int) -> SKTileDefinition? {
        let rules = group.rules.filter { !$0.tileDefinitions.isEmpty }
        guard !rules.isEmpty else { return nil }
        var chosen = rules[0]
        if automappingEnabled {
            let column = cell % columnCount, row = cell / columnCount
            let kind = TileLayoutKind(rawValue: Int(tileSetValue.type.rawValue)) ?? .grid
            let pattern = TileNeighborhood.adjacency(layout: kind, column: column, row: row) { c, r in
                c >= 0 && r >= 0 && c < self.columnCount && r < self.rowCount && self.cellGroups[r * self.columnCount + c] === group
            }
            let typed = rules.map { TileRule(adjacency: TileAdjacency(rawValue: $0.adjacency.rawValue), definitions: $0.tileDefinitions) }
            if let match = TileRuleResolver.rule(in: typed, matching: pattern), let index = typed.firstIndex(where: { $0.adjacency == match.adjacency }) {
                chosen = rules[index]
            }
        }
        // A cell that already shows one of the rule's definitions keeps it.
        if let current = cellDefinitions[cell], chosen.tileDefinitions.contains(where: { $0 === current }) { return current }
        var generator = SystemRandomNumberGenerator()
        return chosen.tileDefinitions[TilePlacement.pick(weights: chosen.tileDefinitions.map { $0.placementWeight }, using: &generator)]
    }

    /// Chooses the definition for a cell from its group and shows it.
    @nonobjc final fileprivate func resolve(_ cell: Int) {
        if let group = cellGroups[cell] { cellDefinitions[cell] = definition(of: group, cell: cell) } else { cellDefinitions[cell] = nil }
        show(cell)
    }

    @nonobjc final fileprivate func resolveAll() {
        // Groups are all in place before the first rule is chosen, so neighbours agree.
        for cell in cellGroups.indices where !explicitCells.contains(cell) { resolve(cell) }
    }

    /// Chooses again for the neighbours of a cell, which may now match another rule.
    @nonobjc final fileprivate func refreshNeighbours(of cell: Int) {
        let kind = TileLayoutKind(rawValue: Int(tileSetValue.type.rawValue)) ?? .grid
        for neighbour in TileNeighborhood.neighbours(layout: kind, column: cell % columnCount, row: cell / columnCount) {
            guard neighbour.column >= 0, neighbour.row >= 0, neighbour.column < columnCount, neighbour.row < rowCount else { continue }
            let other = neighbour.row * columnCount + neighbour.column
            if cellGroups[other] != nil, !explicitCells.contains(other) { resolve(other) }
        }
    }

    /// Puts the cell's definition on the engine map.
    @nonobjc final fileprivate func show(_ cell: Int) {
        let column = cell % columnCount, row = cell / columnCount
        guard let definition = cellDefinitions[cell] else { engineMap[column, row] = nil; return }
        let known = id(of: definition)
        if known.isNew { rebuild() } else { engineMap[column, row] = tile(for: definition, id: known.id) }
    }

    /// The column and row of the cell at a point, or of the nearest cell on the map's edge for a point outside it.
    @nonobjc final fileprivate func coordinates(at position: CGPoint) -> (column: Int, row: Int) {
        guard columnCount > 0, rowCount > 0 else { return (0, 0) }
        let map = engineMap
        if let found = map.tileCoordinates(at: position.vector) { return found }
        let size = map.size, low = Vector2(-map.anchorPoint.x * size.x, -map.anchorPoint.y * size.y)
        let inside = Vector2(min(max(Float(position.x), low.x + 0.001), low.x + size.x - 0.001), min(max(Float(position.y), low.y + 0.001), low.y + size.y - 0.001))
        return map.tileCoordinates(at: inside) ?? (0, 0)
    }
}

extension SKTileMapNode {
    /// Takes an engine map as the node's own, as when a scene file is loaded. A map read from an archive
    /// brings its tile set, so its cells keep their groups and definitions; `texture` makes the textures
    /// of the set's definitions.
    @nonobjc final func adopt(_ map: SpriteGraph.TileMap, texture: (ArchiveTexture) -> SKTexture) {
        columnCount = map.columns
        rowCount = map.rows
        tileSizeValue = CGSize(map.tileSize)
        cellGroups = Array(repeating: nil, count: map.columns * map.rows)
        cellDefinitions = Array(repeating: nil, count: map.columns * map.rows)
        explicitCells = []
        definitionIDs = [:]
        knownDefinitions = []
        let kind: Int
        switch map.layout {
        case .grid: kind = 0
        case .isometric: kind = 1
        case .hexagonalFlat: kind = 2
        case .hexagonalPointy: kind = 3
        }
        if let archived = map as? SpriteKitTileMap {
            let set = SKTileSet()
            let definitions = set.install(archived.archivedTileSet, texture: texture)
            tileSetValue = set
            automappingEnabled = archived.enablesAutomapping
            // The engine map numbers definitions as the archive does, so the ids stay in step.
            for definition in definitions { _ = id(of: definition) }
            for row in 0..<rowCount {
                for column in 0..<columnCount {
                    guard let cell = archived.archivedCell(column: column, row: row),
                          set.tileGroups.indices.contains(cell.group), definitions.indices.contains(cell.definition) else { continue }
                    let index = row * columnCount + column
                    cellGroups[index] = set.tileGroups[cell.group]
                    cellDefinitions[index] = definitions[cell.definition]
                    // The archive chose these definitions; automapping leaves them as they are.
                    explicitCells.insert(index)
                }
            }
        }
        tileSetValue.type = SKTileSetType(rawValue: UInt(kind))!
        map.retainedOwner = self
        engineNode = map
    }
}

extension SKTileMapNode {
    @objc(sk_installEngineNode) override func installEngineNode() { setUp(tileSet: SKTileSet(), columns: 0, rows: 0, tileSize: .zero) }
}

extension SKTileMapNode {
    /// What an archive holds for an empty cell.
    @nonobjc private static let emptyCell: UInt32 = 0x7FFF_FFFF

    @objc(sk_writeArchive:) override func writeArchive(_ coder: NSCoder) {
        super.writeArchive(coder)
        coder.encode(tileSetValue, forKey: "_tileSet")
        // The set itself is in the archive, so there is none to find by name.
        coder.encode(nil as Any?, forKey: "_tileSetName")
        coder.encode(columnCount, forKey: "_currentColumns")
        coder.encode(rowCount, forKey: "_currentRows")
        coder.encode(Double(tileSizeValue.width), forKey: "_tileWidth")
        coder.encode(Double(tileSizeValue.height), forKey: "_tileHeight")
        // One little-endian number a cell, from the bottom row: the group in the high half, the definition in the low.
        var cells = Data(capacity: cellGroups.count * 4)
        var numbers: [ObjectIdentifier: Int] = [:]
        for (index, definition) in tileSetValue.numberedDefinitions.enumerated() { numbers[ObjectIdentifier(definition)] = index }
        for (group, definition) in zip(cellGroups, cellDefinitions) {
            var cell = Self.emptyCell
            if let group, let place = tileSetValue.tileGroups.firstIndex(where: { $0 === group }), let number = definition.flatMap({ numbers[ObjectIdentifier($0)] }),
               place < 0x7FFF, number < 0xFFFF {
                cell = UInt32(place) << 16 | UInt32(number)
            }
            withUnsafeBytes(of: cell.littleEndian) { cells.append(contentsOf: $0) }
        }
        cells.withUnsafeBytes { bytes in
            coder.encodeBytes(bytes.bindMemory(to: UInt8.self).baseAddress, length: bytes.count, forKey: "_rawTiles")
        }
        coder.encode(enableAutomapping, forKey: "_enableAutomapping")
        coder.archiveValue(anchorPoint, forKey: "_anchorPoint")
        coder.archive(color, prefix: "_baseColor", boxed: true)
        coder.archive(boxed: Double(colorBlendFactor), forKey: "_colorMix")
        coder.archive(boxed: blendMode.rawValue, forKey: "_blendMode")
        coder.archive(mask: lightingBitMask, forKey: "_lightingBitMask")
        coder.encode(shader, forKey: "_shader")
    }

    @objc(sk_readArchive:) override func readArchive(_ coder: NSCoder) {
        super.readArchive(coder)
        if let archived = coder.decodeObject(of: SKTileSet.self, forKey: "_tileSet") {
            tileSetValue = archived
        } else if let named = coder.string("_tileSetName").flatMap({ SKTileSet(named: $0) }) {
            tileSetValue = named
        }
        tileSizeValue = CGSize(width: coder.number("_tileWidth"), height: coder.number("_tileHeight"))
        resize(columns: max(coder.integer("_currentColumns"), 0), rows: max(coder.integer("_currentRows"), 0))
        automappingEnabled = coder.flag("_enableAutomapping")
        let definitions = tileSetValue.numberedDefinitions, groups = tileSetValue.tileGroups
        for definition in definitions { _ = id(of: definition) }
        if let cells = coder.bytes("_rawTiles") {
            cells.withUnsafeBytes { bytes in
                for index in 0..<min(cellGroups.count, bytes.count / 4) {
                    let cell = UInt32(littleEndian: bytes.loadUnaligned(fromByteOffset: index * 4, as: UInt32.self))
                    let group = Int(cell >> 16), definition = Int(cell & 0xFFFF)
                    guard groups.indices.contains(group), definitions.indices.contains(definition) else { continue }
                    cellGroups[index] = groups[group]
                    cellDefinitions[index] = definitions[definition]
                    // The archive's choices stay when neighbours change.
                    explicitCells.insert(index)
                }
            }
        }
        rebuild()
        anchorPoint = coder.pointValue("_anchorPoint", CGPoint(x: 0.5, y: 0.5))
        if let archived = coder.color(prefix: "_baseColor") { color = archived }
        colorBlendFactor = coder.number("_colorMix")
        blendMode = SKBlendMode(rawValue: coder.integer("_blendMode")) ?? .alpha
        lightingBitMask = coder.mask("_lightingBitMask")
        if let archived = coder.decodeObject(of: SKShader.self, forKey: "_shader") { shader = archived }
    }
}
