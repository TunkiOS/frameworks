// Between a scene and Model I/O's assets.
#import "Internal.h"
#import <ModelIO/ModelIO.h>
#import <SceneKit/ModelIO.h>

// MARK: From Model I/O

static SCNGeometrySourceSemantic SemanticFor(NSString *attribute) {
    return @{MDLVertexAttributePosition: SCNGeometrySourceSemanticVertex, MDLVertexAttributeNormal: SCNGeometrySourceSemanticNormal,
             MDLVertexAttributeTextureCoordinate: SCNGeometrySourceSemanticTexcoord, MDLVertexAttributeColor: SCNGeometrySourceSemanticColor,
             MDLVertexAttributeTangent: SCNGeometrySourceSemanticTangent, MDLVertexAttributeEdgeCrease: SCNGeometrySourceSemanticEdgeCrease,
             MDLVertexAttributeJointWeights: SCNGeometrySourceSemanticBoneWeights, MDLVertexAttributeJointIndices: SCNGeometrySourceSemanticBoneIndices}[attribute];
}

@implementation SCNGeometryElement (SCNModelIO)
+ (instancetype)geometryElementWithMDLSubmesh:(MDLSubmesh *)submesh {
    SCNGeometryPrimitiveType type = SCNGeometryPrimitiveTypeTriangles;
    NSInteger count = submesh.indexCount / 3;
    NSUInteger bytes = submesh.indexType == MDLIndexBitDepthUInt8 ? 1 : submesh.indexType == MDLIndexBitDepthUInt16 ? 2 : 4;
    MDLMeshBufferMap *map = submesh.indexBuffer.map;
    NSData *indices = [NSData dataWithBytes:map.bytes length:MIN(submesh.indexCount * bytes, submesh.indexBuffer.length)];
    switch (submesh.geometryType) {
        case MDLGeometryTypePoints: type = SCNGeometryPrimitiveTypePoint; count = submesh.indexCount; break;
        case MDLGeometryTypeLines: type = SCNGeometryPrimitiveTypeLine; count = submesh.indexCount / 2; break;
        case MDLGeometryTypeTriangleStrips: type = SCNGeometryPrimitiveTypeTriangleStrip; count = MAX((NSInteger)submesh.indexCount - 2, 0); break;
        case MDLGeometryTypeTriangles: break;
        default: {
            // Quads and polygons become triangles.
            MDLSubmesh *triangles = [[MDLSubmesh alloc] initWithMDLSubmesh:submesh indexType:MDLIndexBitDepthUInt32 geometryType:MDLGeometryTypeTriangles];
            if (triangles && triangles.geometryType == MDLGeometryTypeTriangles) return [self geometryElementWithMDLSubmesh:triangles];
            count = 0;
        }
    }
    return [self geometryElementWithData:indices primitiveType:type primitiveCount:count bytesPerIndex:bytes];
}
@end

@implementation SCNGeometry (SCNModelIO)
+ (instancetype)geometryWithMDLMesh:(MDLMesh *)mesh {
    NSMutableArray *sources = [NSMutableArray array], *elements = [NSMutableArray array], *materials = [NSMutableArray array];
    for (MDLVertexAttribute *attribute in mesh.vertexDescriptor.attributes) {
        SCNGeometrySourceSemantic semantic = SemanticFor(attribute.name);
        NSUInteger kind = attribute.format & 0xF0000, parts = attribute.format & 0xF;
        if (!semantic || !parts || attribute.bufferIndex >= mesh.vertexBuffers.count) continue;
        id<MDLMeshBuffer> buffer = mesh.vertexBuffers[attribute.bufferIndex];
        NSUInteger stride = mesh.vertexDescriptor.layouts[attribute.bufferIndex].stride;
        BOOL floats = kind == MDLVertexFormatFloatBits || kind == MDLVertexFormatHalfBits;
        NSUInteger bytes = kind == MDLVertexFormatFloatBits || kind == MDLVertexFormatUIntBits || kind == MDLVertexFormatIntBits ? 4
            : kind == MDLVertexFormatUCharBits || kind == MDLVertexFormatCharBits || kind == MDLVertexFormatUCharNormalizedBits || kind == MDLVertexFormatCharNormalizedBits ? 1 : 2;
        [sources addObject:[SCNGeometrySource geometrySourceWithData:[NSData dataWithBytes:buffer.map.bytes length:buffer.length] semantic:semantic
                                                         vectorCount:mesh.vertexCount floatComponents:floats componentsPerVector:parts bytesPerComponent:bytes
                                                          dataOffset:attribute.offset dataStride:stride]];
    }
    for (MDLSubmesh *submesh in mesh.submeshes) {
        [elements addObject:[SCNGeometryElement geometryElementWithMDLSubmesh:submesh]];
        [materials addObject:submesh.material ? [SCNMaterial materialWithMDLMaterial:(id _Nonnull)submesh.material] : [SCNMaterial material]];
    }
    SCNGeometry *geometry = [self geometryWithSources:sources elements:elements];
    geometry.materials = materials;
    geometry.name = mesh.name;
    return geometry;
}
@end

static id ContentsOf(MDLMaterialProperty *property) {
    switch (property.type) {
        case MDLMaterialPropertyTypeFloat: return @(property.floatValue);
        case MDLMaterialPropertyTypeFloat3: return SCNXColor(property.float3Value.x, property.float3Value.y, property.float3Value.z, 1);
        case MDLMaterialPropertyTypeFloat4: return SCNXColor(property.float4Value.x, property.float4Value.y, property.float4Value.z, property.float4Value.w);
        case MDLMaterialPropertyTypeColor: return property.color ? [NSColor colorWithCGColor:property.color] : nil;
        case MDLMaterialPropertyTypeURL: return property.URLValue;
        case MDLMaterialPropertyTypeString: return property.stringValue;
        case MDLMaterialPropertyTypeTexture: {
            CGImageRef image = [property.textureSamplerValue.texture imageFromTexture];
            return image ? [[NSImage alloc] initWithCGImage:image size:NSMakeSize(CGImageGetWidth(image), CGImageGetHeight(image))] : nil;
        }
        default: return nil;
    }
}
@implementation SCNMaterial (SCNModelIO)
+ (instancetype)materialWithMDLMaterial:(MDLMaterial *)source {
    SCNMaterial *material = [self material];
    material.name = source.name;
    BOOL physical = [source.scatteringFunction isKindOfClass:[MDLPhysicallyPlausibleScatteringFunction class]];
    material.lightingModelName = physical ? SCNLightingModelPhysicallyBased : SCNLightingModelBlinn;
    void (^take)(MDLMaterialSemantic, SCNMaterialProperty *) = ^(MDLMaterialSemantic semantic, SCNMaterialProperty *slot) {
        id contents = ContentsOf([source propertyWithSemantic:semantic]);
        if (contents) slot.contents = contents;
    };
    take(MDLMaterialSemanticBaseColor, material.diffuse);
    take(MDLMaterialSemanticEmission, material.emission);
    take(MDLMaterialSemanticTangentSpaceNormal, material.normal);
    take(MDLMaterialSemanticAmbientOcclusion, material.ambientOcclusion);
    if (physical) {
        take(MDLMaterialSemanticMetallic, material.metalness);
        take(MDLMaterialSemanticRoughness, material.roughness);
    } else {
        take(MDLMaterialSemanticSpecular, material.specular);
    }
    MDLMaterialProperty *opacity = [source propertyWithSemantic:MDLMaterialSemanticOpacity];
    if (opacity.type == MDLMaterialPropertyTypeFloat) material.transparency = opacity.floatValue;
    material.doubleSided = source.materialFace == MDLMaterialFaceDoubleSided;
    return material;
}
@end

@implementation SCNLight (SCNModelIO)
+ (instancetype)lightWithMDLLight:(MDLLight *)source {
    SCNLight *light = [self light];
    light.name = source.name;
    switch (source.lightType) {
        case MDLLightTypeAmbient: light.type = SCNLightTypeAmbient; break;
        case MDLLightTypeDirectional: light.type = SCNLightTypeDirectional; break;
        case MDLLightTypeSpot: light.type = SCNLightTypeSpot; break;
        case MDLLightTypeProbe: light.type = SCNLightTypeProbe; break;
        default: light.type = SCNLightTypeOmni;
    }
    if ([source isKindOfClass:[MDLPhysicallyPlausibleLight class]]) {
        MDLPhysicallyPlausibleLight *plausible = (id)source;
        if (plausible.color) light.color = [NSColor colorWithCGColor:plausible.color];
        light.intensity = plausible.lumens;
        if (light.type == SCNLightTypeSpot) {
            light.spotInnerAngle = plausible.innerConeAngle;
            light.spotOuterAngle = plausible.outerConeAngle;
        }
        light.attenuationStartDistance = plausible.attenuationStartDistance;
        light.attenuationEndDistance = plausible.attenuationEndDistance;
    }
    return light;
}
@end

@implementation SCNCamera (SCNModelIO)
+ (instancetype)cameraWithMDLCamera:(MDLCamera *)source {
    SCNCamera *camera = [self camera];
    camera.name = source.name;
    camera.zNear = source.nearVisibilityDistance;
    camera.zFar = source.farVisibilityDistance;
    camera.fieldOfView = source.fieldOfView;
    camera.focusDistance = source.focusDistance;
    camera.fStop = source.fStop;
    return camera;
}
@end

@implementation SCNNode (SCNModelIO)
+ (instancetype)nodeWithMDLObject:(MDLObject *)object {
    SCNNode *node = [self node];
    node.name = object.name;
    node.hidden = object.hidden;
    if (object.transform) node.simdTransform = object.transform.matrix;
    if ([object isKindOfClass:[MDLMesh class]]) node.geometry = [SCNGeometry geometryWithMDLMesh:(id)object];
    if ([object isKindOfClass:[MDLLight class]]) node.light = [SCNLight lightWithMDLLight:(id)object];
    if ([object isKindOfClass:[MDLCamera class]]) node.camera = [SCNCamera cameraWithMDLCamera:(id)object];
    for (MDLObject *child in object.children.objects) [node addChildNode:[SCNNode nodeWithMDLObject:child]];
    return node;
}
@end

@implementation SCNScene (SCNModelIO)
+ (instancetype)sceneWithMDLAsset:(MDLAsset *)asset {
    SCNScene *scene = [self scene];
    for (NSUInteger i = 0; i < asset.count; i++) [scene.rootNode addChildNode:[SCNNode nodeWithMDLObject:[asset objectAtIndex:i]]];
    if (asset.endTime > asset.startTime) {
        [scene setAttribute:@(asset.startTime) forKey:SCNSceneStartTimeAttributeKey];
        [scene setAttribute:@(asset.endTime) forKey:SCNSceneEndTimeAttributeKey];
    }
    if (asset.frameInterval > 0) [scene setAttribute:@(1 / asset.frameInterval) forKey:SCNSceneFrameRateAttributeKey];
    return scene;
}
@end

// MARK: To Model I/O

@implementation MDLSubmesh (SCNModelIO)
+ (instancetype)submeshWithSCNGeometryElement:(SCNGeometryElement *)element { return [self submeshWithSCNGeometryElement:element bufferAllocator:nil]; }
+ (instancetype)submeshWithSCNGeometryElement:(SCNGeometryElement *)element bufferAllocator:(id<MDLMeshBufferAllocator>)allocator {
    id<MDLMeshBufferAllocator> maker = allocator ?: [MDLMeshBufferDataAllocator new];
    MDLGeometryType type = MDLGeometryTypeTriangles;
    NSUInteger count = element.primitiveCount * 3;
    switch (element.primitiveType) {
        case SCNGeometryPrimitiveTypePoint: type = MDLGeometryTypePoints; count = element.primitiveCount; break;
        case SCNGeometryPrimitiveTypeLine: type = MDLGeometryTypeLines; count = element.primitiveCount * 2; break;
        case SCNGeometryPrimitiveTypeTriangleStrip: type = MDLGeometryTypeTriangleStrips; count = element.primitiveCount + 2; break;
        default: break;
    }
    NSData *data = element.data;
    NSUInteger bytes = MAX(element.bytesPerIndex, 1);
    if (element.primitiveType == SCNGeometryPrimitiveTypePolygon) {
        // The data has each polygon's size, then their corners; a fan of triangles fills each.
        NSUInteger (^at)(NSUInteger) = ^NSUInteger(NSUInteger i) {
            if ((i + 1) * bytes > data.length) return 0;
            const void *place = (const uint8_t *)data.bytes + i * bytes;
            return bytes == 1 ? *(const uint8_t *)place : bytes == 2 ? *(const uint16_t *)place : *(const uint32_t *)place;
        };
        NSMutableData *fans = [NSMutableData data];
        NSUInteger next = element.primitiveCount;
        for (NSInteger p = 0; p < element.primitiveCount; p++) {
            NSUInteger size = at(p);
            for (NSUInteger i = 2; i < size; i++) {
                uint32_t corners[] = {(uint32_t)at(next), (uint32_t)at(next + i - 1), (uint32_t)at(next + i)};
                [fans appendBytes:corners length:sizeof(corners)];
            }
            next += size;
        }
        data = fans;
        bytes = 4;
        count = fans.length / 4;
    }
    MDLIndexBitDepth depth = bytes == 1 ? MDLIndexBitDepthUInt8 : bytes == 2 ? MDLIndexBitDepthUInt16 : MDLIndexBitDepthUInt32;
    return [[self alloc] initWithIndexBuffer:[maker newBufferWithData:data ?: NSData.data type:MDLMeshBufferTypeIndex] indexCount:count indexType:depth
                                geometryType:type material:nil];
}
@end

@implementation MDLMaterial (SCNModelIO)
+ (instancetype)materialWithSCNMaterial:(SCNMaterial *)source {
    BOOL physical = [source.lightingModelName isEqualToString:SCNLightingModelPhysicallyBased];
    MDLScatteringFunction *function = physical ? [MDLPhysicallyPlausibleScatteringFunction new] : [MDLScatteringFunction new];
    MDLMaterial *material = [[self alloc] initWithName:source.name ?: @"" scatteringFunction:function];
    void (^give)(NSString *, MDLMaterialSemantic, SCNMaterialProperty *) = ^(NSString *name, MDLMaterialSemantic semantic, SCNMaterialProperty *slot) {
        id contents = slot.contents;
        MDLMaterialProperty *property = nil;
        if ([contents isKindOfClass:[NSNumber class]]) property = [[MDLMaterialProperty alloc] initWithName:name semantic:semantic float:[contents floatValue]];
        else if ([contents isKindOfClass:[NSURL class]]) property = [[MDLMaterialProperty alloc] initWithName:name semantic:semantic URL:contents];
        else if ([contents isKindOfClass:[NSString class]]) property = [[MDLMaterialProperty alloc] initWithName:name semantic:semantic string:contents];
        else if ([contents isKindOfClass:[NSColor class]]) property = [[MDLMaterialProperty alloc] initWithName:name semantic:semantic color:[contents CGColor]];
        else if ([contents isKindOfClass:[NSImage class]]) {
            CGImageRef image = [contents CGImageForProposedRect:NULL context:nil hints:nil];
            size_t width = CGImageGetWidth(image), height = CGImageGetHeight(image);
            NSMutableData *pixels = [NSMutableData dataWithLength:width * height * 4];
            CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
            CGContextRef context = CGBitmapContextCreate(pixels.mutableBytes, width, height, 8, width * 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
            CGColorSpaceRelease(space);
            if (context) {
                CGContextDrawImage(context, CGRectMake(0, 0, width, height), image);
                CGContextRelease(context);
                MDLTextureSampler *sampler = [MDLTextureSampler new];
                sampler.texture = [[MDLTexture alloc] initWithData:pixels topLeftOrigin:YES name:name dimensions:(vector_int2){(int)width, (int)height}
                                                         rowStride:width * 4 channelCount:4 channelEncoding:MDLTextureChannelEncodingUInt8 isCube:NO];
                property = [[MDLMaterialProperty alloc] initWithName:name semantic:semantic textureSampler:sampler];
            }
        }
        if (property) [material setProperty:property];
    };
    give(@"baseColor", MDLMaterialSemanticBaseColor, source.diffuse);
    give(@"emission", MDLMaterialSemanticEmission, source.emission);
    give(@"ambientOcclusion", MDLMaterialSemanticAmbientOcclusion, source.ambientOcclusion);
    if ([source.normal.contents isKindOfClass:[NSImage class]] || [source.normal.contents isKindOfClass:[NSURL class]])
        give(@"normal", MDLMaterialSemanticTangentSpaceNormal, source.normal);
    if (physical) {
        give(@"metallic", MDLMaterialSemanticMetallic, source.metalness);
        give(@"roughness", MDLMaterialSemanticRoughness, source.roughness);
    } else {
        give(@"specular", MDLMaterialSemanticSpecular, source.specular);
    }
    [material setProperty:[[MDLMaterialProperty alloc] initWithName:@"opacity" semantic:MDLMaterialSemanticOpacity float:(float)source.transparency]];
    material.materialFace = source.doubleSided ? MDLMaterialFaceDoubleSided : MDLMaterialFaceFront;
    return material;
}
@end

@implementation MDLMesh (SCNModelIO)
+ (instancetype)meshWithSCNGeometry:(SCNGeometry *)geometry { return [self meshWithSCNGeometry:geometry bufferAllocator:nil]; }
+ (instancetype)meshWithSCNGeometry:(SCNGeometry *)geometry bufferAllocator:(id<MDLMeshBufferAllocator>)allocator {
    id<MDLMeshBufferAllocator> maker = allocator ?: [MDLMeshBufferDataAllocator new];
    NSDictionary *names = @{SCNGeometrySourceSemanticVertex: MDLVertexAttributePosition, SCNGeometrySourceSemanticNormal: MDLVertexAttributeNormal,
                            SCNGeometrySourceSemanticTexcoord: MDLVertexAttributeTextureCoordinate, SCNGeometrySourceSemanticColor: MDLVertexAttributeColor,
                            SCNGeometrySourceSemanticTangent: MDLVertexAttributeTangent};
    MDLVertexDescriptor *descriptor = [MDLVertexDescriptor new];
    NSMutableArray *buffers = [NSMutableArray array], *submeshes = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    NSUInteger vertices = [geometry geometrySourcesForSemantic:SCNGeometrySourceSemanticVertex].firstObject.vectorCount;
    for (SCNGeometrySource *source in geometry.geometrySources) {
        NSString *name = names[source.semantic];
        if (!name || [seen containsObject:name] || !source.floatComponents || source.bytesPerComponent != 4) continue;
        [seen addObject:name];
        NSUInteger index = buffers.count, size = source.componentsPerVector * 4;
        NSMutableData *packed = [NSMutableData dataWithLength:vertices * size];
        NSData *data = source.data;
        for (NSUInteger i = 0; i < MIN(vertices, (NSUInteger)source.vectorCount); i++) {
            NSUInteger from = source.dataOffset + i * source.dataStride;
            if (from + size <= data.length) memcpy((uint8_t *)packed.mutableBytes + i * size, (const uint8_t *)data.bytes + from, size);
        }
        descriptor.attributes[index] = [[MDLVertexAttribute alloc] initWithName:name format:MDLVertexFormatFloatBits | source.componentsPerVector offset:0 bufferIndex:index];
        descriptor.layouts[index] = [[MDLVertexBufferLayout alloc] initWithStride:size];
        [buffers addObject:[maker newBufferWithData:packed type:MDLMeshBufferTypeVertex]];
    }
    [geometry.geometryElements enumerateObjectsUsingBlock:^(SCNGeometryElement *element, NSUInteger i, BOOL *stop) {
        MDLSubmesh *submesh = [MDLSubmesh submeshWithSCNGeometryElement:element bufferAllocator:maker];
        if (geometry.materials.count) submesh.material = [MDLMaterial materialWithSCNMaterial:geometry.materials[i % geometry.materials.count]];
        [submeshes addObject:submesh];
    }];
    MDLMesh *mesh = [[self alloc] initWithVertexBuffers:buffers vertexCount:vertices descriptor:descriptor submeshes:submeshes];
    mesh.name = geometry.name ?: @"";
    return mesh;
}
@end

@implementation MDLLight (SCNModelIO)
+ (instancetype)lightWithSCNLight:(SCNLight *)source {
    MDLPhysicallyPlausibleLight *light = [MDLPhysicallyPlausibleLight new];
    light.name = source.name ?: @"";
    light.lightType = [source.type isEqualToString:SCNLightTypeAmbient] ? MDLLightTypeAmbient : [source.type isEqualToString:SCNLightTypeDirectional] ? MDLLightTypeDirectional
        : [source.type isEqualToString:SCNLightTypeSpot] ? MDLLightTypeSpot : [source.type isEqualToString:SCNLightTypeProbe] ? MDLLightTypeProbe : MDLLightTypePoint;
    if ([source.color isKindOfClass:[NSColor class]]) light.color = [source.color CGColor];
    light.lumens = (float)source.intensity;
    light.innerConeAngle = (float)source.spotInnerAngle;
    light.outerConeAngle = (float)source.spotOuterAngle;
    light.attenuationStartDistance = (float)source.attenuationStartDistance;
    light.attenuationEndDistance = (float)source.attenuationEndDistance;
    return (id)light;
}
@end

@implementation MDLCamera (SCNModelIO)
+ (instancetype)cameraWithSCNCamera:(SCNCamera *)source {
    MDLCamera *camera = [self new];
    camera.name = source.name ?: @"";
    camera.nearVisibilityDistance = (float)source.zNear;
    camera.farVisibilityDistance = (float)source.zFar;
    camera.fieldOfView = (float)source.fieldOfView;
    camera.focusDistance = (float)source.focusDistance;
    camera.fStop = (float)source.fStop;
    return camera;
}
@end

@implementation MDLObject (SCNModelIO)
+ (instancetype)objectWithSCNNode:(SCNNode *)node { return [self objectWithSCNNode:node bufferAllocator:nil]; }
+ (instancetype)objectWithSCNNode:(SCNNode *)node bufferAllocator:(id<MDLMeshBufferAllocator>)allocator {
    MDLObject *object = node.geometry ? [MDLMesh meshWithSCNGeometry:(id _Nonnull)node.geometry bufferAllocator:allocator] : node.light ? [MDLLight lightWithSCNLight:(id _Nonnull)node.light]
        : node.camera ? [MDLCamera cameraWithSCNCamera:(id _Nonnull)node.camera] : [MDLObject new];
    if (node.name) object.name = (id _Nonnull)node.name;
    object.hidden = node.hidden;
    object.transform = [[MDLTransform alloc] initWithMatrix:node.simdTransform];
    for (SCNNode *child in node.childNodes) [object addChild:[MDLObject objectWithSCNNode:child bufferAllocator:allocator]];
    return (id)object;
}
@end

@implementation MDLAsset (SCNModelIO)
+ (instancetype)assetWithSCNScene:(SCNScene *)scene { return [self assetWithSCNScene:scene bufferAllocator:nil]; }
+ (instancetype)assetWithSCNScene:(SCNScene *)scene bufferAllocator:(id<MDLMeshBufferAllocator>)allocator {
    MDLAsset *asset = [[self alloc] initWithBufferAllocator:allocator];
    for (SCNNode *node in scene.rootNode.childNodes) [asset addObject:[MDLObject objectWithSCNNode:node bufferAllocator:allocator]];
    return asset;
}
@end
