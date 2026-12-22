// Scenes, their files, and nodes that stand for another file.
#import "Internal.h"
#import <ModelIO/ModelIO.h>
#import <SceneKit/ModelIO.h>

@implementation SCNScene {
    NSMutableDictionary<NSString *, id> *_attributes;
    NSMutableArray<SCNNode *> *_particleNodes;
}
- (instancetype)init {
    if ((self = [super init])) {
        self.scnx_root = [SCNNode node];
        _physicsWorld = [SCNPhysicsWorld new];
        _physicsWorld.scnx_scene = self;
        _background = [SCNMaterialProperty scnx_propertyWithContents:nil];
        _lightingEnvironment = [SCNMaterialProperty scnx_propertyWithContents:nil];
        _fogDensityExponent = 1;
        _fogColor = SCNXColor(1, 1, 1, 1);
        _screenSpaceReflectionSampleCount = 64;
        _screenSpaceReflectionMaximumDistance = 1000;
        _screenSpaceReflectionStride = 8;
        _attributes = [@{SCNSceneStartTimeAttributeKey: @0, SCNSceneEndTimeAttributeKey: @0, SCNSceneFrameRateAttributeKey: @60,
                         SCNSceneUpAxisAttributeKey: SCNXValue(((SCNVector3){0, 1, 0}))} mutableCopy];
        _scnx_stage = SCNXStageMake(self);
    }
    return self;
}
+ (instancetype)scene { return [self new]; }
- (SCNNode *)rootNode { return _scnx_root; }
- (void)setScnx_root:(SCNNode *)root {
    _scnx_root = root;
    root.scnx_scene = self;
}
- (id)attributeForKey:(NSString *)key { return _attributes[key]; }
- (void)setAttribute:(id)attribute forKey:(NSString *)key { _attributes[key] = attribute; }

// MARK: Files

+ (instancetype)sceneNamed:(NSString *)name { return [self sceneNamed:name inDirectory:nil options:nil]; }
+ (instancetype)sceneNamed:(NSString *)name inDirectory:(NSString *)directory options:(NSDictionary *)options {
    NSURL *url = [NSBundle.mainBundle URLForResource:name withExtension:nil subdirectory:directory];
    for (NSString *type in SCNXReadableExtensions()) {
        if (url || name.pathExtension.length) break;
        url = [NSBundle.mainBundle URLForResource:name withExtension:type subdirectory:directory];
    }
    return url ? [self sceneWithURL:url options:options error:NULL] : nil;
}
+ (instancetype)sceneWithURL:(NSURL *)url options:(NSDictionary *)options error:(NSError **)error {
    // Reading first gives the file system's own error.
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:error];
    if (!data) return nil;
    return (id)[[[SCNSceneSource alloc] initWithURL:url options:options] sceneWithOptions:options error:error];
}
- (BOOL)writeToURL:(NSURL *)url options:(NSDictionary *)options delegate:(id<SCNSceneExportDelegate>)delegate progressHandler:(SCNSceneExportProgressHandler)progress {
    BOOL stop = NO;
    NSError *error = nil;
    if (progress) progress(0, nil, &stop);
    if (stop) return NO;
    NSString *type = url.pathExtension.lowercaseString;
    BOOL written = NO;
    if ([type isEqualToString:@"scn"] || !type.length) {
        if ([delegate respondsToSelector:@selector(writeImage:withSceneDocumentURL:originalImageURL:)]) {
            SCNXWalk(self.rootNode, ^BOOL(SCNNode *node) {
                for (SCNMaterial *material in node.geometry.materials) for (SCNMaterialProperty *slot in @[material.diffuse, material.normal, material.metalness, material.roughness, material.emission]) {
                    if ([slot.contents isKindOfClass:[NSImage class]]) [delegate writeImage:slot.contents withSceneDocumentURL:url originalImageURL:nil];
                }
                return YES;
            });
        }
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:NO error:&error];
        written = [data writeToURL:url options:NSDataWritingAtomic error:&error];
    } else if ([MDLAsset canExportFileExtension:type]) {
        written = [[MDLAsset assetWithSCNScene:self] exportAssetToURL:url error:&error];
    } else {
        error = [NSError errorWithDomain:SCNErrorDomain code:0 userInfo:@{NSLocalizedDescriptionKey: [NSString stringWithFormat:@"Scenes can't be written as .%@ files.", type]}];
    }
    if (progress) progress(written ? 1 : 0, written ? nil : error, &stop);
    return written;
}

// MARK: Particles

- (void)addParticleSystem:(SCNParticleSystem *)system withTransform:(SCNMatrix4)transform {
    if (!system) return;
    SCNNode *node = [SCNNode node];
    node.transform = transform;
    [node addParticleSystem:system];
    // A scene's own systems aren't on any node a program can see.
    if (!_particleNodes) _particleNodes = [NSMutableArray new];
    [_particleNodes addObject:node];
}
- (void)removeParticleSystem:(SCNParticleSystem *)system {
    for (SCNNode *node in [_particleNodes copy]) if ([node.particleSystems containsObject:system]) [_particleNodes removeObject:node];
}
- (void)removeAllParticleSystems { [_particleNodes removeAllObjects]; }
- (NSArray<SCNParticleSystem *> *)particleSystems { return [_particleNodes valueForKeyPath:@"@unionOfArrays.particleSystems"]; }
- (NSArray<SCNNode *> *)scnx_particleNodes { return [_particleNodes copy] ?: @[]; }

// MARK: Archiving

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.rootNode forKey:@"sceneRoot"];
    [coder encodeObject:_physicsWorld forKey:@"world"];
    [coder encodeObject:_background forKey:@"backdrop"];
    [coder encodeObject:_lightingEnvironment forKey:@"environment"];
    [coder encodeObject:_fogColor forKey:@"fogTint"];
    double numbers[] = {_fogStartDistance, _fogEndDistance, _fogDensityExponent, _wantsScreenSpaceReflection, _screenSpaceReflectionSampleCount,
                        _screenSpaceReflectionMaximumDistance, _screenSpaceReflectionStride, _paused};
    [coder encodeBytes:(const uint8_t *)numbers length:sizeof(numbers) forKey:@"numbers"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    SCNNode *root = [coder decodeObjectOfClass:[SCNNode class] forKey:@"sceneRoot"];
    if (root) self.scnx_root = root;
    SCNPhysicsWorld *world = [coder decodeObjectOfClass:[SCNPhysicsWorld class] forKey:@"world"];
    if (world) {
        _physicsWorld = world;
        world.scnx_scene = self;
    }
    _background = [coder decodeObjectOfClass:[SCNMaterialProperty class] forKey:@"backdrop"] ?: _background;
    _lightingEnvironment = [coder decodeObjectOfClass:[SCNMaterialProperty class] forKey:@"environment"] ?: _lightingEnvironment;
    _fogColor = [coder decodeObjectOfClass:[NSColor class] forKey:@"fogTint"] ?: _fogColor;
    NSUInteger length = 0;
    double numbers[8];
    const uint8_t *bytes = [coder decodeBytesForKey:@"numbers" returnedLength:&length];
    if (bytes && length == sizeof(numbers)) {
        memcpy(numbers, bytes, length);
        _fogStartDistance = numbers[0];
        _fogEndDistance = numbers[1];
        _fogDensityExponent = numbers[2];
        _wantsScreenSpaceReflection = numbers[3] != 0;
        _screenSpaceReflectionSampleCount = (NSInteger)numbers[4];
        _screenSpaceReflectionMaximumDistance = numbers[5];
        _screenSpaceReflectionStride = numbers[6];
        _paused = numbers[7] != 0;
    }
    return self;
}
@end

// MARK: Sources

@implementation SCNSceneSource {
    NSDictionary *_options;
    SCNScene *_scene;
}
+ (instancetype)sceneSourceWithURL:(NSURL *)url options:(NSDictionary *)options { return [[self alloc] initWithURL:url options:options]; }
+ (instancetype)sceneSourceWithData:(NSData *)data options:(NSDictionary *)options { return [[self alloc] initWithData:data options:options]; }
- (instancetype)initWithURL:(NSURL *)url options:(NSDictionary *)options {
    if (!url) return nil;
    if ((self = [super init])) {
        _url = [url copy];
        _options = [options copy];
    }
    return self;
}
- (instancetype)initWithData:(NSData *)data options:(NSDictionary *)options {
    if (!data) return nil;
    if ((self = [super init])) {
        _data = [data copy];
        _options = [options copy];
    }
    return self;
}
- (SCNScene *)scnx_read:(NSError **)error {
    NSData *data = _data ?: [NSData dataWithContentsOfURL:(id _Nonnull)_url options:0 error:error];
    if (!data) return nil;
    // One of our own archives, else what the engine reads, else what Model I/O does.
    if (data.length > 8 && memcmp(data.bytes, "bplist00", 8) == 0) {
        NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
        reader.decodingFailurePolicy = NSDecodingFailurePolicySetErrorAndReturn;
        SCNScene *own = [reader decodeObjectOfClass:[SCNScene class] forKey:NSKeyedArchiveRootObjectKey];
        if (own && !reader.error && own.rootNode.childNodes.count) return own;
    }
    SCNScene *scene = [SCNScene scene];
    NSError *failure = nil;
    if (SCNXReadScene(_url, data, scene, &failure)) return scene;
    if (_url && [MDLAsset canImportFileExtension:_url.pathExtension.lowercaseString]) {
        MDLAsset *asset = [[MDLAsset alloc] initWithURL:(id _Nonnull)_url];
        if (asset.count) return [SCNScene sceneWithMDLAsset:asset];
    }
    if (error) *error = failure;
    return nil;
}
- (SCNScene *)sceneWithOptions:(NSDictionary *)options error:(NSError **)error {
    if (!_scene) _scene = [self scnx_read:error];
    NSDictionary *all = _options ?: options;
    NSString *policy = options[SCNSceneSourceAnimationImportPolicyKey] ?: all[SCNSceneSourceAnimationImportPolicyKey];
    if (_scene && policy) SCNXWalk(_scene.rootNode, ^BOOL(SCNNode *node) {
        for (NSString *key in node.animationKeys) {
            SCNAnimationPlayer *player = [node animationPlayerForKey:key];
            if ([policy isEqualToString:SCNSceneSourceAnimationImportPolicyDoNotPlay]) player.paused = YES;
            if ([policy isEqualToString:SCNSceneSourceAnimationImportPolicyPlay]) player.animation.repeatCount = 1;
            if ([policy isEqualToString:SCNSceneSourceAnimationImportPolicyPlayUsingSceneTimeBase]) player.animation.usesSceneTimeBase = YES;
        }
        return YES;
    });
    return _scene;
}
- (SCNScene *)sceneWithOptions:(NSDictionary *)options statusHandler:(SCNSceneSourceStatusHandler)handler {
    BOOL stop = NO;
    if (handler) handler(0, SCNSceneSourceStatusParsing, nil, &stop);
    if (stop) return nil;
    NSError *error = nil;
    SCNScene *scene = [self sceneWithOptions:options error:&error];
    if (handler) handler(1, scene ? SCNSceneSourceStatusComplete : SCNSceneSourceStatusError, error, &stop);
    return scene;
}
- (id)propertyForKey:(NSString *)key {
    if ([key isEqualToString:SCNSceneSourceAssetUpAxisKey]) return [self sceneWithOptions:nil error:NULL] ? SCNXValue(((SCNVector3){0, 1, 0})) : nil;
    NSDictionary *attributes = _url ? [NSFileManager.defaultManager attributesOfItemAtPath:(id _Nonnull)_url.path error:NULL] : nil;
    if ([key isEqualToString:SCNSceneSourceAssetCreatedDateKey]) return attributes[NSFileCreationDate];
    if ([key isEqualToString:SCNSceneSourceAssetModifiedDateKey]) return attributes[NSFileModificationDate];
    return nil;
}
/// The scene's objects, by their names or, without one, by where they are.
- (NSArray<NSArray *> *)scnx_entries {
    SCNScene *scene = [self sceneWithOptions:nil error:NULL];
    NSMutableArray *entries = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    void (^add)(id, NSString *) = ^(id object, NSString *name) {
        if (!object || [seen containsObject:[NSValue valueWithNonretainedObject:object]]) return;
        [seen addObject:[NSValue valueWithNonretainedObject:object]];
        [entries addObject:@[object, name ?: [NSString stringWithFormat:@"%@-%lu", [object class], (unsigned long)entries.count]]];
    };
    if (!scene) return entries;
    add(scene, @"scene");
    SCNXWalk(scene.rootNode, ^BOOL(SCNNode *node) {
        if (node != scene.rootNode) add(node, node.name);
        add(node.geometry, node.geometry.name);
        for (SCNMaterial *material in node.geometry.materials) add(material, material.name);
        add(node.light, node.light.name);
        add(node.camera, node.camera.name);
        add(node.skinner, nil);
        add(node.morpher, nil);
        for (NSString *key in node.animationKeys) add([node animationPlayerForKey:key].animation, key);
        return YES;
    });
    return entries;
}
- (id)entryWithIdentifier:(NSString *)uid withClass:(Class)cls {
    for (NSArray *entry in [self scnx_entries]) {
        BOOL wantsOld = cls == [CAAnimation class] && [entry[0] isKindOfClass:[SCNAnimation class]];
        if ([entry[1] isEqualToString:uid] && (wantsOld || [entry[0] isKindOfClass:cls])) return wantsOld ? [CAAnimation animationWithSCNAnimation:entry[0]] : entry[0];
    }
    return nil;
}
- (NSArray<NSString *> *)identifiersOfEntriesWithClass:(Class)cls {
    NSMutableArray *names = [NSMutableArray array];
    for (NSArray *entry in [self scnx_entries]) {
        if ([entry[0] isKindOfClass:cls] || (cls == [CAAnimation class] && [entry[0] isKindOfClass:[SCNAnimation class]])) [names addObject:entry[1]];
    }
    return names;
}
- (NSArray<id> *)entriesPassingTest:(NS_NOESCAPE BOOL (^)(id, NSString *, BOOL *))predicate {
    NSMutableArray *found = [NSMutableArray array];
    BOOL stop = NO;
    for (NSArray *entry in [self scnx_entries]) {
        if (predicate(entry[0], entry[1], &stop)) [found addObject:entry[0]];
        if (stop) break;
    }
    return found;
}
@end

// MARK: References

@implementation SCNReferenceNode
- (instancetype)initWithURL:(NSURL *)url {
    if (!url) return nil;
    if ((self = [super init])) _referenceURL = [url copy];
    return self;
}
+ (instancetype)referenceNodeWithURL:(NSURL *)url { return [[self alloc] initWithURL:url]; }
- (void)load {
    if (_loaded) return;
    SCNScene *scene = [SCNScene sceneWithURL:_referenceURL options:nil error:NULL];
    if (!scene) return;
    for (SCNNode *child in scene.rootNode.childNodes) [self addChildNode:child];
    _loaded = YES;
}
- (void)unload {
    for (SCNNode *child in self.childNodes) [child removeFromParentNode];
    _loaded = NO;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNReferenceNode *copy = [super copyWithZone:zone];
    copy->_loaded = NO;
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    // The file holds the children.
    if (_loaded) [coder encodeObject:@[] forKey:@"children"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self && _loadingPolicy == SCNReferenceLoadingPolicyImmediate) {
        _loaded = NO;
        [self load];
    }
    return self;
}
@end
