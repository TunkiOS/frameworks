import CoreGraphics
import Foundation
import ModelIO
import simd

// The expected values were recorded from Apple's Model I/O on macOS 27.0.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}
func near(_ a: Float, _ b: Float, _ tolerance: Float = 1e-4) -> Bool { abs(a - b) <= tolerance }
func near<V: SIMD>(_ a: V, _ b: V, _ tolerance: Float = 1e-4) -> Bool where V.Scalar == Float { (a.indices).allSatisfy { near(a[$0], b[$0], tolerance) } }
func all(_ objects: any NSFastEnumeration) -> [Any] {
    var found: [Any] = [], iterator = NSFastEnumerationIterator(objects)
    while let object = iterator.next() { found.append(object) }
    return found
}
let folder = FileManager.default.temporaryDirectory.appendingPathComponent("ModelIOTests-\(UUID().uuidString)")
func write(_ text: String, _ name: String) -> URL {
    let url = folder.appendingPathComponent(name)
    try! Data(text.utf8).write(to: url)
    return url
}

func testAnimatedValues() {
    let scalar = MDLAnimatedScalar()
    check(!scalar.isAnimated() && scalar.timeSampleCount == 0 && scalar.precision == .undefined && scalar.interpolation == .linear, "empty")
    scalar.setFloat(1, atTime: 1)
    scalar.setFloat(3, atTime: 3)
    check(scalar.floatValue(atTime: 2) == 2 && scalar.doubleValue(atTime: 9) == 3 && scalar.isAnimated() && scalar.precision == .float, "scalar")
    check(scalar.minimumTime == 1 && scalar.maximumTime == 3 && scalar.keyTimes == [1, 3], "times")
    let copy = scalar.copy() as! MDLAnimatedScalar
    scalar.setFloat(8, atTime: 1)
    check(copy.floatValue(atTime: 1) == 1, "a copy's own keys")
    scalar.interpolation = .constant
    check(scalar.floatValue(atTime: 2) == 8, "constant")
    scalar.clear()
    check(scalar.timeSampleCount == 0, "clear")

    let vector = MDLAnimatedVector3()
    vector.setFloat3([1, 2, 3], atTime: 0)
    vector.setDouble3([3, 4, 5], atTime: 2)
    check(vector.float3Value(atTime: 1) == [2, 3, 4], "vector")
    let turn = MDLAnimatedQuaternion()
    turn.setFloatQuaternion(simd_quatf(angle: 1, axis: [0, 0, 1]), atTime: 0)
    check(near(turn.floatQuaternionValue(atTime: 0).angle, 1), "quaternion")
    let matrix = MDLAnimatedMatrix4x4()
    matrix.setFloat4x4(matrix_float4x4(diagonal: [2, 3, 4, 1]), atTime: 0)
    check(matrix.float4x4Value(atTime: 0).columns.1.y == 3, "matrix")
    let array = MDLAnimatedVector3Array(elementCount: 2)
    check(array.elementCount == 2 && array.timeSampleCount == 0, "array")
}

func testTransforms() {
    let transform = MDLTransform()
    check(transform.matrix == matrix_identity_float4x4 && !transform.resetsTransform, "identity")
    transform.translation = [1, 2, 3]
    transform.scale = [2, 2, 2]
    check(transform.matrix.columns.3 == [1, 2, 3, 1] && near(transform.matrix.columns.0.x, 2), "matrix")
    let keyed = MDLTransform()
    var moved = matrix_identity_float4x4
    moved.columns.3 = [4, 5, 6, 1]
    keyed.setMatrix(moved, forTime: 2)
    check(near(keyed.translation(atTime: 2), [4, 5, 6]) && keyed.keyTimes.contains(2), "a keyed matrix")
    check(near(MDLTransform(matrix: moved).translation, [4, 5, 6]), "from a matrix")

    let parent = MDLObject(), child = MDLObject()
    parent.transform = transform
    child.transform = MDLTransform(matrix: moved)
    parent.addChild(child)
    check(near(MDLTransform.globalTransform(with: child, atTime: 0).columns.3, [9, 12, 15, 1]), "global")

    let stack = MDLTransformStack()
    let move = stack.addTranslateOp("move", inverse: false)
    stack.addRotateZOp("turn", inverse: false).animatedValue.setFloat(90, atTime: 0)
    move.animatedValue.setFloat3([1, 0, 0], atTime: 0)
    check(stack.count() == 2 && stack.transformOps.count == 2 && move.name == "move" && !move.isInverseOp(), "stack")
    check(stack.transformOps[0] === move, "the same operation object")
    check(near(stack.float4x4(atTime: 0).columns.3, [1, 0, 0, 1]), "a stack's matrix")
    check(stack.animatedValue(withName: "move") === move.animatedValue, "a value by name")
}

func testBuffers() {
    let buffer = MDLMeshBufferData(type: .vertex, length: 8)
    buffer.fill(Data([1, 2, 3]), offset: 2)
    check([UInt8](buffer.data) == [0, 0, 1, 2, 3, 0, 0, 0] && buffer.length == 8 && buffer.type == .vertex, "fill")
    buffer.map().bytes.storeBytes(of: 9, as: UInt8.self)
    check(buffer.data[0] == 9, "map")
    let allocator = MDLMeshBufferDataAllocator()
    let made = allocator.newBuffer(with: Data([5, 6]), type: .index)
    check(made.length == 2 && made.type == .index && made.allocator === allocator, "allocator")
    check(allocator.newZone(100).capacity == 100, "zone")
}

// The allocator no header declares, reached by its name and used through the public protocol.
func testDefaultAllocator() {
    guard let type = NSClassFromString("MDLMeshBufferAllocatorDefault") as? NSObject.Type else { return check(false, "the class is exported") }
    check(type.superclass() == NSObject.self, "a plain object")
    guard let allocator = type.init() as? any MDLMeshBufferAllocator else { return check(false, "an allocator") }
    let empty = allocator.newBuffer(16, type: .vertex)
    check(NSStringFromClass(Swift.type(of: empty as AnyObject)) == "MDLMeshBufferData", "a buffer in memory")
    check(empty.length == 16, "of the length asked for")
    check(empty.type == .vertex, "of the type asked for")
    check(empty.allocator === allocator && empty.zone == nil, "it made the buffer, in no zone")
    let filled = allocator.newBuffer(with: Data([5, 6, 7]), type: .index)
    check(filled.length == 3 && filled.type == .index && filled.allocator === allocator, "a buffer of data")
    let zone = allocator.newZone(64)
    check(NSStringFromClass(Swift.type(of: zone as AnyObject)) == "MDLMeshBufferZoneDefault" && zone.capacity == 64, "a zone")
    let inZone = allocator.newBuffer(from: zone, length: 8, type: .vertex)
    check(inZone?.length == 8 && inZone?.allocator === allocator, "a buffer of a zone")
    let dataInZone = allocator.newBuffer(from: zone, data: Data([1, 2]), type: .index)
    check(dataInZone?.length == 2 && dataInZone?.type == .index, "data in a zone")
    for selector in ["newZone:", "newZoneForBuffersWithSize:andType:", "newBuffer:type:", "newBufferWithData:type:",
                     "newBufferFromZone:length:type:", "newBufferFromZone:data:type:"] {
        check(type.instancesRespond(to: NSSelectorFromString(selector)), selector)
    }
}

func testVertexDescriptors() {
    let descriptor = MDLVertexDescriptor()
    check(descriptor.attributes.count == 31 && descriptor.layouts.count == 31, "31 of each")
    descriptor.addOrReplaceAttribute(MDLVertexAttribute(name: MDLVertexAttributePosition, format: .float3, offset: 0, bufferIndex: 0))
    descriptor.addOrReplaceAttribute(MDLVertexAttribute(name: MDLVertexAttributeNormal, format: .float3, offset: 0, bufferIndex: 0))
    check(descriptor.attributes.count == 31, "in the unused places")
    descriptor.setPackedOffsets()
    descriptor.setPackedStrides()
    check(descriptor.attributeNamed(MDLVertexAttributeNormal)?.offset == 12, "packed offsets")
    check((descriptor.layouts[0] as! MDLVertexBufferLayout).stride == 24, "packed strides")
    let copy = MDLVertexDescriptor(vertexDescriptor: descriptor)
    descriptor.removeAttributeNamed(MDLVertexAttributeNormal)
    check(descriptor.attributeNamed(MDLVertexAttributeNormal) == nil && copy.attributeNamed(MDLVertexAttributeNormal) != nil, "remove")
    descriptor.reset()
    check(descriptor.attributeNamed(MDLVertexAttributePosition) == nil, "reset")
}

func testMeshes() {
    let box = MDLMesh(boxWithExtent: [2, 4, 6], segments: [1, 1, 1], inwardNormals: false, geometryType: .triangles, allocator: nil)
    check(box.vertexCount == 24 && box.vertexBuffers.count == 1 && box.submeshes?.count == 1, "box")
    check(near(box.boundingBox.maxBounds, [1, 2, 3]) && near(box.boundingBox.minBounds, [-1, -2, -3]), "bounds")
    let submesh = box.submeshes![0] as! MDLSubmesh
    check(submesh.indexCount == 36 && submesh.geometryType == .triangles && submesh.material != nil, "submesh")
    let positions = box.vertexAttributeData(forAttributeNamed: MDLVertexAttributePosition)!
    check(positions.format == .float3 && positions.stride == 32, "position data")
    check(box.vertexAttributeData(forAttributeNamed: "none") == nil, "no data")
    let empty = MDLMesh(bufferAllocator: nil)
    check(empty.vertexCount == 0 && empty.boundingBox.minBounds == [0, 0, 0] && empty.boundingBox.maxBounds == [-1, -1, -1], "an empty mesh")

    let descriptor = MDLVertexDescriptor()
    descriptor.addOrReplaceAttribute(MDLVertexAttribute(name: MDLVertexAttributePosition, format: .float3, offset: 0, bufferIndex: 0))
    descriptor.layouts[0] = MDLVertexBufferLayout(stride: 12)
    box.vertexDescriptor = descriptor
    check(box.vertexAttributeData(forAttributeNamed: MDLVertexAttributePosition)!.stride == 12, "another layout")
    check(near(box.boundingBox.maxBounds, [1, 2, 3]), "keeps the positions")
    box.addNormals(withAttributeNamed: MDLVertexAttributeNormal, creaseThreshold: 0.5)
    check(box.vertexDescriptor.attributeNamed(MDLVertexAttributeNormal) != nil, "normals")

    let sphere = MDLMesh.newEllipsoid(withRadii: [1, 1, 1], radialSegments: 8, verticalSegments: 8, geometryType: .triangles, inwardNormals: false, hemisphere: false, allocator: nil)
    check(sphere.vertexCount > 0 && near(sphere.boundingBox.maxBounds.y, 1), "sphere")
    let finer = MDLMesh.newSubdividedMesh(MDLMesh(boxWithExtent: [1, 1, 1], segments: [1, 1, 1], inwardNormals: false, geometryType: .quads, allocator: nil), submeshIndex: 0, subdivisionLevels: 1)
    check(finer != nil && finer!.vertexCount > 0, "subdivide")

    let made = MDLSubmesh(mdlSubmesh: submesh, indexType: .uInt32, geometryType: .triangles)
    check(made?.indexType == .uInt32 && made?.indexCount == 36 && made?.indexBuffer.length == 144, "a converted submesh")
}

func testObjects() {
    let top = MDLObject(), child = MDLObject(), leaf = MDLMesh(boxWithExtent: [1, 1, 1], segments: [1, 1, 1], inwardNormals: false, geometryType: .triangles, allocator: nil)
    (top.name, child.name, leaf.name) = ("top", "child", "leaf")
    top.addChild(child)
    child.addChild(leaf)
    check(leaf.path == "/top/child/leaf" && child.parent === top && top.children.count == 1, "path")
    check(top.children[0] === child && top.components.isEmpty, "children")
    check(top.componentConforming(to: MDLObjectContainerComponent.self) == nil, "the children aren't a component")
    check(near(top.boundingBox(atTime: 0).maxBounds, [0.5, 0.5, 0.5]), "bounds")
    var found: [String] = []
    var stop: ObjCBool = false
    top.enumerateChildObjects(of: MDLMesh.self, root: top, using: { object, _ in found.append(object.name) }, stopPointer: &stop)
    check(found == ["leaf"], "enumerate")

    let transform = MDLTransform()
    top.setComponent(transform, for: MDLComponent.self)
    check(top.transform == nil && top.components.count == 1, "set for one protocol")
    top.transform = transform
    check(top.transform === transform && top[MDLTransformComponent.self] === transform, "transform")
    top.transform = nil
    check(top.transform === transform, "nil leaves the component")
    check(all(child.children).map { ($0 as! MDLObject).name } == ["leaf"], "enumeration of a container")
}

func testCameras() {
    let camera = MDLCamera()
    check(camera.projection == .perspective && near(camera.nearVisibilityDistance, 0.1) && camera.farVisibilityDistance == 1000 && near(camera.fStop, 5.6) && near(camera.sensorAspect, 1.5), "defaults")
    camera.look(at: [0, 0, 0], from: [0, 0, 5])
    check(near(camera.transform!.matrix.columns.3, [0, 0, 5, 1]), "look")
    let kernel = camera.bokehKernel(withSize: [4, 4])
    let texels = [UInt8](kernel.texelDataWithTopLeftOrigin()!)
    check(kernel.name == "bokeh" && kernel.dimensions == [4, 4] && kernel.channelCount == 4 && kernel.mipLevelCount == 1 && !kernel.isCube, "bokeh")
    check(texels.count == 64 && texels[3] == 255 && texels[0] == 0 && texels[(1 * 4 + 1) * 4] == 255 && texels[4 * 4] == 0, "bokeh texels")
    let two = MDLStereoscopicCamera()
    check(two.interPupillaryDistance == 63 && two.leftVergence == 0 && two.overlap == 0, "stereoscopic")
    check(near(two.leftViewMatrix.columns.3.x, -0.63) && near(two.rightViewMatrix.columns.3.x, 0.63), "views")
    check(two.leftProjectionMatrix == two.projectionMatrix && near(two.projectionMatrix.columns.0.x, 1.30841), "projections")
}

func testLights() {
    let light = MDLPhysicallyPlausibleLight()
    check(light.lumens == 1000 && light.innerConeAngle == 22.5 && light.outerConeAngle == 45 && light.attenuationEndDistance == 200, "defaults")
    light.color = CGColor(srgbRed: 1, green: 0.5, blue: 0, alpha: 1)
    check(light.color!.components!.map { Float($0) } == [1, 0.5, 0, 1], "color")
    check(MDLAreaLight().areaRadius == 0 && MDLLight().lightType == .unknown, "others")
    check(MDLLight().irradiance(atPoint: [0, 0, 0]).takeUnretainedValue().numberOfComponents == 4, "irradiance")
    let missing = MDLPhotometricLight(iesProfile: URL(fileURLWithPath: "/nowhere.ies"))
    check(missing != nil && missing!.sphericalHarmonicsCoefficients?.isEmpty != false, "a light without a profile")
}

func cube(_ values: [UInt8], size: Int = 8, name: String = "cube") -> MDLTexture {
    var texels: [UInt8] = []
    for value in values { for _ in 0..<(size * size) { texels += [value, value, value, 255] } }
    return MDLTexture(data: Data(texels), topLeftOrigin: true, name: name, dimensions: [Int32(size), Int32(size * 6)], rowStride: size * 4, channelCount: 4, channelEncoding: .uint8, isCube: true)
}

func testLightProbes() {
    let source = cube([200, 0, 0, 0, 0, 0])
    let probe = MDLLightProbe(reflectiveTexture: source, irradianceTexture: source)
    check(probe.reflectiveTexture === source && probe.sphericalHarmonicsLevel == 0, "probe")
    probe.generateSphericalHarmonics(fromIrradiance: 2)
    check(probe.sphericalHarmonicsLevel == 2 && !probe.sphericalHarmonicsCoefficients!.isEmpty, "harmonics")
    let baked = MDLLightProbe(textureSize: 8, forLocation: MDLTransform(), lightsToConsider: [], objectsToConsider: [], reflectiveCubemap: source, irradianceCubemap: nil)
    check(baked?.reflectiveTexture !== source && baked?.reflectiveTexture?.name == "" && baked?.reflectiveTexture?.dimensions == [8, 48], "a baked probe's copy")
}

func testTextures() {
    let texture = MDLTexture(data: Data([1, 2, 3, 255, 4, 5, 6, 255, 7, 8, 9, 255, 10, 11, 12, 255]), topLeftOrigin: true, name: "four", dimensions: [2, 2], rowStride: 8, channelCount: 4, channelEncoding: .uint8, isCube: false)
    check(texture.name == "four" && texture.dimensions == [2, 2] && texture.rowStride == 8 && !texture.hasAlphaValues, "texture")
    check([UInt8](texture.texelDataWithBottomLeftOrigin()!).prefix(4) == [7, 8, 9, 255], "bottom left")
    let image = texture.imageFromTexture()!.takeUnretainedValue()
    check(image.width == 2 && image.bitsPerPixel == 32, "image")
    let file = folder.appendingPathComponent("four.png")
    check(texture.write(to: file), "write")
    let read = MDLTexture(named: file.path)
    check(read?.dimensions == [2, 2] && read?.name == "", "named by a path")
    check([UInt8](read!.texelDataWithTopLeftOrigin()!) == [UInt8](texture.texelDataWithTopLeftOrigin()!), "the same texels")
    check(MDLTexture(named: "missing.png") == nil, "no such image")
    check(MDLTexture(named: "four.png", assetResolver: MDLPathAssetResolver(path: folder.path))?.dimensions == [2, 2], "through a resolver")

    let six = MDLTexture(cubeWithImagesNamed: Array(repeating: file.path, count: 6))
    check(six?.dimensions == [2, 12] && six?.isCube == true && six?.name == "", "six images")
    let one = MDLTexture(cubeWithImagesNamed: [file.path])
    check(one?.isCube == true && one?.name == file.path && one?.dimensions == [2, 2], "one image")
    let none = MDLTexture(cubeWithImagesNamed: Array(repeating: "missing.png", count: 6))
    check(none?.isCube == true && none?.dimensions == [0, 0], "missing images")

    let lit = cube([200, 0, 0, 0, 0, 0])
    let rough = MDLTexture.irradianceTextureCube(with: lit, name: nil, dimensions: [8, 8], roughness: 1)
    check(rough.dimensions == [8, 48] && rough.mipLevelCount == 1 && rough.name == "" && rough.channelEncoding == .uint8, "irradiance")
    let row = [UInt8](rough.texelDataWithTopLeftOrigin()!)[(3 * 8 * 4)..<(4 * 8 * 4)]
    let reds = stride(from: row.startIndex, to: row.endIndex, by: 4).map { Int(row[$0]) }
    check(zip(reds, [82, 92, 103, 109, 109, 103, 93, 82]).allSatisfy { abs($0 - $1) <= 4 }, "irradiance texels \(reds)")
    let levels = MDLTexture.irradianceTextureCube(with: lit, name: "sky", dimensions: [8, 8])
    check(levels.mipLevelCount == 4 && levels.name == "sky" && levels.texelDataWithTopLeftOrigin(atMipLevel: 1, create: false) != nil, "irradiance levels")

    let board = MDLCheckerboardTexture(divisions: 2, name: "board", dimensions: [4, 4], channelCount: 4, channelEncoding: .uint8, color1: CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), color2: CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1))
    check(board.divisions == 2 && board.texelDataWithTopLeftOrigin()?.count == 64, "checkerboard")
    check(MDLNoiseTexture(scalarNoiseWithSmoothness: 0.5, name: nil, textureDimensions: [8, 8], channelCount: 4, channelEncoding: .uint8, grayscale: true).texelDataWithTopLeftOrigin()?.count == 256, "noise")
    let sky = MDLSkyCubeTexture(name: "sky", channelEncoding: .uint8, textureDimensions: [16, 16], turbidity: 0.5, sunElevation: 0.5, upperAtmosphereScattering: 0.5, groundAlbedo: 0.5)
    check(sky.isCube && sky.turbidity == 0.5 && sky.dimensions == [16, 96], "sky")
}

func testMaterials() {
    let function = MDLPhysicallyPlausibleScatteringFunction()
    let material = MDLMaterial(name: "paint", scatteringFunction: function)
    check(material.name == "paint" && material.scatteringFunction === function && function.version == 1, "material")
    let color = material.property(with: .baseColor)!
    check(color === function.baseColor && material["baseColor"] === color && color.type == .color, "base color")
    check(material.properties(with: .baseColor).count == 1 && material.count == 16, "properties")
    check((function as AnyObject).value(forKey: "normal") == nil, "a property without a value")
    check(all(material).count == 16, "enumeration")
    check(near(function.roughness.floatValue, 0.9), "roughness")

    let property = MDLMaterialProperty(name: "p", semantic: .roughness, float: 0.25)
    check(property.type == .float && property.floatValue == 0.25, "float")
    property.stringValue = "four.png"
    check(property.type == .string, "string")
    material.setProperty(property)
    check(material.propertyNamed("p") === property, "set")
    let resolver = MDLPathAssetResolver(path: "/nowhere")
    material.resolveTextures(with: resolver)
    check(property.urlValue?.path == "/nowhere/four.png" && property.type == .string && property.stringValue == "four.png", "resolved without a file")
    material.loadTextures(using: resolver)
    check(property.type == .string && property.textureSamplerValue == nil, "nothing to load")
    let image = MDLMaterialProperty(name: "i", semantic: .userDefined, string: "four.png")
    material.setProperty(image)
    material.loadTextures(using: MDLPathAssetResolver(path: folder.path))
    check(image.urlValue?.lastPathComponent == "four.png" && image.stringValue == "four.png" && image.textureSamplerValue?.texture?.dimensions == [2, 2] && image.type == .texture, "loaded")

    let sampler = MDLTextureSampler(), filter = MDLTextureFilter()
    filter.sWrapMode = .repeat
    sampler.hardwareFilter = filter
    property.textureSamplerValue = sampler
    check(property.textureSamplerValue === sampler && sampler.hardwareFilter === filter && filter.minFilter == .linear, "sampler")
    let copy = property.copy() as! MDLMaterialProperty
    check(copy !== property && copy.name == "p" && copy.type == .texture, "copy")
    let connection = MDLMaterialPropertyConnection(output: property, input: copy)
    check(connection.output === property && connection.input === copy, "connection")
    let node = MDLMaterialPropertyNode(inputs: [], outputs: [], evaluationFunction: { _ in })
    let graph = MDLMaterialPropertyGraph(nodes: [node], connections: [])
    graph.evaluate()
    check(graph.nodes.count == 1 && graph.inputs.isEmpty, "graph")
    material.remove(property)
    check(material.propertyNamed("p") == nil, "remove")
}

/// Apple's graph can't be made with properties, so what its documentation says is only checked here.
func testGraphs() {
    func property(_ name: String, _ value: Float = 0) -> MDLMaterialProperty { MDLMaterialProperty(name: name, semantic: .userDefined, float: value) }
    let (a, b, c, d) = (property("a", 3), property("b"), property("c"), property("d"))
    let double = MDLMaterialPropertyNode(inputs: [a], outputs: [b]) { $0.outputs[0].floatValue = $0.inputs[0].floatValue * 2 }
    let add = MDLMaterialPropertyNode(inputs: [c], outputs: [d]) { $0.outputs[0].floatValue = $0.inputs[0].floatValue + 1 }
    let graph = MDLMaterialPropertyGraph(nodes: [add, double], connections: [MDLMaterialPropertyConnection(output: b, input: c)])
    graph.evaluate()
    check(d.floatValue == 7 && c.name == "c", "evaluated in order: \(d.floatValue)")
}

func testSkeletons() {
    let skeleton = MDLSkeleton(name: "bones", jointPaths: ["hip", "hip/knee"])
    check(skeleton.name == "bones" && skeleton.jointPaths.count == 2 && skeleton.jointBindTransforms.elementCount == 2, "skeleton")
    check(skeleton.jointBindTransforms.precision == .undefined, "not set")
    skeleton.jointBindTransforms.__setFloat4x4([matrix_identity_float4x4, matrix_float4x4(diagonal: [2, 2, 2, 1])], count: 2)
    check(skeleton.jointBindTransforms.precision == .float, "set")
    let copy = skeleton.copy() as! MDLSkeleton
    check(copy.jointPaths == skeleton.jointPaths && copy.jointBindTransforms.precision == .undefined, "a copy's transforms")
    let walk = MDLPackedJointAnimation(name: "walk", jointPaths: ["hip", "hip/knee"])
    check(walk.translations.elementCount == 2 && walk.rotations.elementCount == 2 && walk.scales.elementCount == 2, "animation")
    let bind = MDLAnimationBindComponent()
    (bind.skeleton, bind.jointAnimation, bind.jointPaths) = (skeleton, walk, ["hip"])
    check(bind.skeleton === skeleton && bind.jointAnimation === walk, "bind")
    let other = bind.copy() as! MDLAnimationBindComponent
    check(other.skeleton === skeleton && other.jointPaths == nil, "a copy of the bind")
}

func testVoxels() {
    let asset = MDLAsset()
    asset.add(MDLMesh(boxWithExtent: [2, 2, 2], segments: [1, 1, 1], inwardNormals: false, geometryType: .triangles, allocator: nil))
    let voxels = MDLVoxelArray(asset: asset, divisions: 4, patchRadius: 0)
    check(voxels.count > 0 && voxels.voxelIndices()!.count == Int(voxels.count) * 16, "voxels")
    check(voxels.coarseMesh() != nil, "mesh")
    let few = MDLVoxelArray(data: Data(count: 16), boundingBox: MDLAxisAlignedBoundingBox(maxBounds: [1, 1, 1], minBounds: [0, 0, 0]), voxelExtent: 0.5)
    check(few.count == 1 && few.voxelExists(atIndex: [0, 0, 0, 0], allowAnyX: false, allowAnyY: false, allowAnyZ: false, allowAnyShell: false), "one voxel")
    few.setVoxelAtIndex([1, 0, 0, 0])
    check(few.count == 2, "another")
}

func testAssets() {
    let asset = MDLAsset()
    check(asset.upAxis == [0, 1, 0] && asset.url == nil && asset.resolver is MDLRelativeAssetResolver && asset.vertexDescriptor == nil, "defaults")
    check(asset.count == 0 && asset.boundingBox.maxBounds == [-1, -1, -1], "empty")
    let box = MDLMesh(boxWithExtent: [2, 2, 2], segments: [1, 1, 1], inwardNormals: false, geometryType: .triangles, allocator: nil)
    box.name = "box"
    asset.add(box)
    asset.upAxis = [0, 0, 1]
    check(asset.count == 1 && asset[0] === box && asset[9] == nil && asset.object(at: 0) === box, "objects")
    check(asset.childObjects(of: MDLMesh.self).count == 1 && near(asset.boundingBox.maxBounds, [1, 1, 1]), "search")
    check(asset.object(atPath: "/box") === box, "by path")
    let copy = asset.copy() as! MDLAsset
    check(copy.count == 0 && copy.upAxis == [0, 1, 0], "a copy has nothing that was set")

    check(MDLAsset.canImportFileExtension("obj") && MDLAsset.canExportFileExtension("stl") && !MDLAsset.canImportFileExtension("txt"), "extensions")
    let file = folder.appendingPathComponent("box.obj")
    try! asset.export(to: file)
    let read = MDLAsset(url: file)
    check(read.count == 1 && read.url == file, "read")
    let mesh = read.childObjects(of: MDLMesh.self).first as! MDLMesh
    check(near(mesh.boundingBox.maxBounds, [1, 1, 1]) && mesh.submeshes!.count == 1, "the same box")
    read.remove(read[0]!)
    check(read.count == 0, "remove")
    var error: NSError?
    let bad = MDLAsset(url: folder.appendingPathComponent("none.obj"), vertexDescriptor: nil, bufferAllocator: nil, preserveTopology: false, error: &error)
    check(bad.count == 0 && error != nil, "a missing file")

    _ = write("newmtl red\nKd 1 0 0\nmap_Kd four.png\n", "m.mtl")
    let textured = MDLAsset(url: write("mtllib m.mtl\nv 0 0 0\nv 1 0 0\nv 0 1 0\nvt 0 0\nvt 1 0\nvt 0 1\nusemtl red\nf 1/1 2/2 3/3\n", "t.obj"))
    let material = ((textured.childObjects(of: MDLMesh.self).first as! MDLMesh).submeshes![0] as! MDLSubmesh).material
    check(material?.name == "red", "a material file")
    textured.loadTextures()
    check(material!.properties(with: .baseColor).contains { $0.textureSamplerValue?.texture?.dimensions == [2, 2] }, "its image")
}

func testResolvers() {
    let asset = MDLAsset(), relative = MDLRelativeAssetResolver(asset: asset)
    check(!relative.canResolveAssetNamed("a.png"), "without a URL")
    let loaded = MDLAsset(url: folder.appendingPathComponent("box.obj")), beside = MDLRelativeAssetResolver(asset: loaded)
    check(beside.canResolveAssetNamed("missing.png") && beside.resolveAssetNamed("missing.png").path == folder.path + "/missing.png", "beside")
    check(beside.resolveAssetNamed("/x/y.png").path == "/x/y.png", "an absolute path")
    let path = MDLPathAssetResolver(path: "/a")
    check(path.path == "/a" && path.canResolveAssetNamed("none") && path.resolveAssetNamed("b.png").path == "/a/b.png", "path")
}

try! FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
testAnimatedValues()
testTransforms()
testBuffers()
testDefaultAllocator()
testVertexDescriptors()
testMeshes()
testObjects()
testCameras()
testLights()
testLightProbes()
testTextures()
testMaterials()
if Bundle(for: MDLAsset.self).bundlePath.hasPrefix("/System/") == false { testGraphs() }
testSkeletons()
testVoxels()
testAssets()
testResolvers()
try? FileManager.default.removeItem(at: folder)
print("ModelIO tests passed")
