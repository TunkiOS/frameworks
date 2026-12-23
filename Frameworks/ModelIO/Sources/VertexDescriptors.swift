import Foundation
import ModelIOPrivate
import SceneModel

// Vertex descriptors. Their attributes and layouts are arrays programs change in place, 31 of each to start; the engine's
// descriptor decides offsets and strides.

@objc @implementation extension MDLVertexBufferLayout {
    var stride: UInt = 0

    init(stride: UInt) {
        self.stride = stride
        super.init()
    }

    override init() { super.init() }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { MDLVertexBufferLayout(stride: stride) }
}

@objc @implementation extension MDLVertexAttribute {
    @nonobjc final var value = VertexAttribute()

    init(name: String, format: MDLVertexFormat, offset: UInt, bufferIndex: UInt) {
        value = VertexAttribute(name: name, format: VertexFormat(rawValue: format.rawValue), offset: Int(offset),
                                bufferIndex: Int(bufferIndex))
        super.init()
    }

    override init() { super.init() }

    var name: String { get { value.name } set { value.name = newValue } }
    var format: MDLVertexFormat {
        get { MDLVertexFormat(value.format) }
        set { value.format = VertexFormat(rawValue: newValue.rawValue) }
    }
    var offset: UInt { get { UInt(value.offset) } set { value.offset = Int(newValue) } }
    var bufferIndex: UInt { get { UInt(value.bufferIndex) } set { value.bufferIndex = Int(newValue) } }
    var time: TimeInterval { get { value.time } set { value.time = newValue } }
    var initializationValue: vector_float4 { get { value.initializationValue } set { value.initializationValue = newValue } }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { MDLVertexAttribute(value) }

    open override var description: String {
        "<MDLVertexAttribute: \(value.name), format 0x\(String(value.format.rawValue, radix: 16)), offset \(value.offset), buffer \(value.bufferIndex)>"
    }
}

extension MDLVertexAttribute {
    convenience init(_ value: VertexAttribute) {
        self.init()
        self.value = value
    }
}

extension MDLVertexFormat {
    init(_ format: VertexFormat) { self = MDLVertexFormat(rawValue: format.rawValue) ?? .invalid }
}

@objc @implementation extension MDLVertexDescriptor {
    @nonobjc final var attributeList = NSMutableArray()
    @nonobjc final var layoutList = NSMutableArray()

    override init() {
        super.init()
        value = VertexDescriptor()
    }

    init(vertexDescriptor: MDLVertexDescriptor) {
        super.init()
        value = vertexDescriptor.value
    }

    var attributes: NSMutableArray {
        get { attributeList }
        set { attributeList = NSMutableArray(array: newValue) }
    }

    var layouts: NSMutableArray {
        get { layoutList }
        set { layoutList = NSMutableArray(array: newValue) }
    }

    func attributeNamed(_ name: String) -> MDLVertexAttribute? { attributeObjects.first { $0.name == name } }

    /// The attribute goes in the place of one of its name and time, or the first unused place, or a new one.
    func addOrReplaceAttribute(_ attribute: MDLVertexAttribute) {
        let before = value
        var after = before
        after.addOrReplaceAttribute(attribute.value)
        if after.attributes.count > before.attributes.count {
            attributeList.add(attribute)
        } else if let index = before.attributes.indices.first(where: { before.attributes[$0] != after.attributes[$0] })
                    ?? before.attributes.firstIndex(of: attribute.value) {
            attributeList.replaceObject(at: index, with: attribute)
        }
    }

    func removeAttributeNamed(_ name: String) {
        for (index, attribute) in attributeObjects.enumerated() where attribute.name == name {
            attributeList.replaceObject(at: index, with: MDLVertexAttribute())
        }
    }

    func reset() { value = VertexDescriptor() }

    func setPackedOffsets() {
        var packed = value
        packed.setPackedOffsets()
        for (attribute, new) in zip(attributeObjects, packed.attributes) { attribute.offset = UInt(new.offset) }
    }

    func setPackedStrides() {
        var packed = value
        packed.setPackedStrides()
        for (layout, new) in zip(layoutObjects, packed.layouts) { layout.stride = UInt(new.stride) }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { MDLVertexDescriptor(value) }

    open override var description: String {
        let value = value
        return "<MDLVertexDescriptor: attributes "
            + value.validAttributes.map { "\($0.name) +\($0.offset) [\($0.bufferIndex)]" }.joined(separator: ", ")
            + "; strides \(value.layouts.map(\.stride).filter { $0 > 0 })>"
    }
}

extension MDLVertexDescriptor {
    /// A descriptor of new objects with an engine descriptor's values.
    convenience init(_ value: VertexDescriptor) {
        self.init()
        self.value = value
    }

    private final var attributeObjects: [MDLVertexAttribute] { attributeList.compactMap { $0 as? MDLVertexAttribute } }
    private final var layoutObjects: [MDLVertexBufferLayout] { layoutList.compactMap { $0 as? MDLVertexBufferLayout } }

    /// The values of the objects in the arrays; setting them makes new objects.
    final var value: VertexDescriptor {
        get {
            VertexDescriptor(attributes: attributeObjects.map(\.value), layouts: layoutObjects.map { VertexBufferLayout(stride: Int($0.stride)) })
        }
        set {
            attributeList = NSMutableArray(array: newValue.attributes.map { MDLVertexAttribute($0) })
            layoutList = NSMutableArray(array: newValue.layouts.map { MDLVertexBufferLayout(stride: UInt($0.stride)) })
        }
    }
}
