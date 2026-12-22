import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel

// MDLObject, the node of an asset's hierarchy, with its components, and the container of its children. The objects keep the
// graph a program builds; the engine answers paths, lookups and bounds over a copy of it (EngineScene).

/// A value a header declares nonnull that can be missing, as nil for its Objective-C callers.
func orNil<Object: AnyObject>(_ object: Object?) -> Object { unsafeBitCast(object, to: Object.self) }

@objc @implementation extension MDLObject {
    /// The components, by the name of the protocol each was set for, in order.
    @nonobjc final var componentList: [(name: String, component: any MDLComponent)] = []
    @nonobjc final var container: (any MDLObjectContainerComponent)?

    var name: String = ""
    weak var parent: MDLObject?
    var instance: MDLObject?
    var hidden: Bool = false

    override init() { super.init() }

    var components: [any MDLComponent] { componentList.map(\.component) }

    @objc(setComponent:forProtocol:) func setComponent(_ component: any MDLComponent, for protocol: Protocol) {
        setComponent(component, named: NSStringFromProtocol(`protocol`))
    }

    /// The component set for the protocol. Children aren't one: they have their own property.
    @objc(componentConformingToProtocol:) func componentConforming(to protocol: Protocol) -> (any MDLComponent)? { component(named: NSStringFromProtocol(`protocol`)) }

    subscript(key: Protocol) -> (any MDLComponent)? {
        @objc(objectForKeyedSubscript:) get { component(named: NSStringFromProtocol(key)) }
        @objc(setObject:forKeyedSubscript:) set { setComponent(newValue, named: NSStringFromProtocol(key)) }
    }

    var transform: (any MDLTransformComponent)? {
        get { component(named: "MDLTransformComponent") as? any MDLTransformComponent }
        set { setComponent(newValue, named: "MDLTransformComponent") }
    }

    var children: any MDLObjectContainerComponent {
        get {
            if let container { return container }
            let made = MDLObjectContainer()
            container = made
            return made
        }
        set { container = newValue }
    }

    var path: String {
        let scene = EngineScene()
        _ = scene.object(for: root)
        return scene.object(for: self).path
    }

    @objc(objectAtPath:) func atPath(_ path: String) -> MDLObject {
        let scene = EngineScene()
        return orNil(scene.object(for: self).object(atPath: path).flatMap(scene.peer))
    }

    func addChild(_ child: MDLObject) {
        children.add(child)
        child.parent = self
    }

    @objc(enumerateChildObjectsOfClass:root:usingBlock:stopPointer:) func enumerateChildObjects(of objectClass: AnyClass, root: MDLObject,
                               using block: @escaping (MDLObject, UnsafeMutablePointer<ObjCBool>) -> Void,
                               stopPointer: UnsafeMutablePointer<ObjCBool>) {
        func visit(_ object: MDLObject) {
            for child in object.childObjects {
                if stopPointer.pointee.boolValue { return }
                if child.isKind(of: objectClass) { block(child, stopPointer) }
                if stopPointer.pointee.boolValue { return }
                visit(child)
            }
        }
        visit(root)
    }

    func boundingBox(atTime time: TimeInterval) -> MDLAxisAlignedBoundingBox {
        MDLAxisAlignedBoundingBox(EngineScene().object(for: self).boundingBox(at: time))
    }

    open override var description: String { "<\(type(of: self)): \(name)>" }
}

extension MDLObject {
    final func component(named name: String) -> (any MDLComponent)? { componentList.first { $0.name == name }?.component }

    // QUIRK: setting nil leaves the component that was there. Seen on macOS 27.0; pinned by testObjects in Tests/main.swift.
    final func setComponent(_ component: (any MDLComponent)?, named name: String) {
        guard let component else { return }
        if let index = componentList.firstIndex(where: { $0.name == name }) {
            componentList[index].component = component
        } else {
            componentList.append((name, component))
        }
    }

    /// The topmost object above this one.
    final var root: MDLObject {
        var node = self
        while let parent = node.parent { node = parent }
        return node
    }

    final var childObjects: [MDLObject] { container?.objects ?? [] }

    /// The engine object that stands for this one: the one it holds, or a new one.
    final var engineObject: ModelObject {
        switch self {
        case let mesh as MDLMesh: mesh.engineMesh()
        case let camera as MDLCamera: camera.camera
        case let light as MDLLight: light.light
        case let voxels as MDLVoxelArray: voxels.voxels
        case let skeleton as MDLSkeleton: skeleton.skeleton
        case let animation as MDLPackedJointAnimation: animation.animation
        default: ModelObject()
        }
    }

    /// An object of the class for an engine's object, holding it, with its name, transform and children: what a load, or
    /// other work of the engine, hands a program.
    static func adopting(_ object: ModelObject) -> MDLObject {
        let peer: MDLObject
        switch object {
        case let mesh as ModelMesh: peer = MDLMesh(adopting: mesh)
        case let camera as ModelStereoscopicCamera: peer = MDLStereoscopicCamera().holding(camera)
        case let camera as ModelCamera: peer = MDLCamera().holding(camera)
        case let voxels as VoxelArray: peer = MDLVoxelArray(engine: voxels)
        case let skeleton as ModelSkeleton: peer = MDLSkeleton.peer(of: skeleton)
        case let animation as ModelPackedJointAnimation: peer = MDLPackedJointAnimation.peer(of: animation)
        case let light as LightProbe: peer = MDLLightProbe().holding(light)
        case let light as PhotometricLight: peer = MDLPhotometricLight().holding(light)
        case let light as AreaLight: peer = MDLAreaLight().holding(light)
        case let light as PhysicallyPlausibleLight: peer = MDLPhysicallyPlausibleLight().holding(light)
        case let light as ModelLight: peer = MDLLight().holding(light)
        default: peer = MDLObject()
        }
        peer.name = object.name
        peer.hidden = object.isHidden
        switch object.transform {
        case let transform as ModelTransform: peer.transform = MDLTransform(engine: transform)
        case let stack as ModelTransformStack: peer.transform = MDLTransformStack(engine: stack)
        case let transform as PeerTransform: peer.transform = transform.object
        default: break
        }
        // QUIRK: a loaded object's bind component is set for MDLComponent, not for its class's protocol. Seen on macOS 27.0;
        // pinned by testSkeletons in Tests/main.swift.
        if let bind = object.animationBind {
            peer.setComponent(MDLAnimationBindComponent.peer(of: bind), named: "MDLComponent")
        }
        for child in object.childList { peer.addChild(adopting(child)) }
        return peer
    }
}

@objc @implementation extension MDLObjectContainer {
    @nonobjc final var list = NSMutableArray()

    @objc(addObject:) func add(_ object: MDLObject) { list.add(object) }
    @objc(removeObject:) func remove(_ object: MDLObject) { list.removeObject(identicalTo: object) }
    var count: UInt { UInt(list.count) }
    var objects: [MDLObject] { list.compactMap { $0 as? MDLObject } }

    subscript(index: UInt) -> MDLObject {
        @objc(objectAtIndexedSubscript:) get { orNil(index < count ? list[Int(index)] as? MDLObject : nil) }
    }

    @objc(countByEnumeratingWithState:objects:count:)
    func countByEnumerating(with state: UnsafeMutablePointer<NSFastEnumerationState>,
                            objects buffer: AutoreleasingUnsafeMutablePointer<AnyObject?>, count len: UInt) -> UInt {
        UInt(list.countByEnumerating(with: state, objects: buffer, count: Int(len)))
    }
}

/// A transient copy of a hierarchy as engine objects, for the work the engine does over one: paths, lookups, bounds, global
/// transforms, baking and export. Meshes' buffers are read where they are; cameras and lights are the engine's own objects.
final class EngineScene {
    private var engines: [ObjectIdentifier: ModelObject] = [:]
    private var peers: [ObjectIdentifier: MDLObject] = [:]

    /// The engine object of `peer` and all under it, made once per scene.
    func object(for peer: MDLObject) -> ModelObject {
        if let made = engines[ObjectIdentifier(peer)] { return made }
        let object = peer.engineObject
        engines[ObjectIdentifier(peer)] = object
        peers[ObjectIdentifier(object)] = peer
        object.name = peer.name
        object.isHidden = peer.hidden
        object.transform = peer.transform.map(engineTransform)
        object.animationBind = (peer.component(named: "MDLComponent") as? MDLAnimationBindComponent)?.engine
        object.children = ModelObjectContainer()
        for child in peer.childObjects { object.addChild(self.object(for: child)) }
        return object
    }

    /// The object an engine object of this scene stands for.
    func peer(of object: ModelObject) -> MDLObject? { peers[ObjectIdentifier(object)] }
}
