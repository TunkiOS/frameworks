// What bends a geometry: skinners and morphers.
#import "Internal.h"

@implementation SCNSkinner
- (instancetype)init {
    if ((self = [super init])) {
        _baseGeometryBindTransform = SCNMatrix4Identity;
        _bones = @[];
    }
    return self;
}
+ (instancetype)skinnerWithBaseGeometry:(SCNGeometry *)geometry bones:(NSArray<SCNNode *> *)bones boneInverseBindTransforms:(NSArray<NSValue *> *)transforms
                            boneWeights:(SCNGeometrySource *)weights boneIndices:(SCNGeometrySource *)indices {
    SCNSkinner *skinner = [self new];
    skinner->_baseGeometry = geometry;
    skinner->_bones = [bones copy];
    skinner->_boneInverseBindTransforms = [transforms copy];
    if (!transforms) {
        // The bones as they are now are how the geometry was made.
        NSMutableArray *now = [NSMutableArray array];
        for (SCNNode *bone in bones) [now addObject:SCNXValue(SCNMatrix4Invert(bone.worldTransform))];
        skinner->_boneInverseBindTransforms = now;
    }
    skinner->_boneWeights = weights;
    skinner->_boneIndices = indices;
    skinner->_skeleton = bones.firstObject;
    return skinner;
}
SCNX_CODING
@end

@implementation SCNMorpher {
    SCNXAnimator *_animator;
    NSArray<NSNumber *> *_weights;
}
- (instancetype)init {
    if ((self = [super init])) {
        _targets = @[];
        _weights = @[];
    }
    return self;
}
SCNX_ANIMATABLE
SCNX_CODING
- (void)setTargets:(NSArray<SCNGeometry *> *)targets {
    _targets = [targets copy] ?: @[];
    NSMutableArray *weights = [NSMutableArray array];
    for (NSUInteger i = 0; i < _targets.count; i++) [weights addObject:i < _weights.count ? _weights[i] : @0];
    _weights = weights;
}
- (NSArray<NSNumber *> *)weights { return _weights; }
- (void)setWeights:(NSArray<NSNumber *> *)weights { SCNX_CHANGE(@"weights"); _weights = weights ?: @[]; }
- (void)setWeight:(CGFloat)weight forTargetAtIndex:(NSUInteger)index {
    if (index >= _weights.count) return;
    NSMutableArray *weights = [_weights mutableCopy];
    weights[index] = @(weight);
    self.weights = weights;
}
- (CGFloat)weightForTargetAtIndex:(NSUInteger)index { return index < _weights.count ? _weights[index].doubleValue : 0; }
- (NSUInteger)scnx_indexOf:(NSString *)name {
    return [_targets indexOfObjectPassingTest:^BOOL(SCNGeometry *target, NSUInteger i, BOOL *stop) { return [target.name isEqualToString:name]; }];
}
- (void)setWeight:(CGFloat)weight forTargetNamed:(NSString *)name { [self setWeight:weight forTargetAtIndex:[self scnx_indexOf:name]]; }
- (CGFloat)weightForTargetNamed:(NSString *)name { return [self weightForTargetAtIndex:[self scnx_indexOf:name]]; }

// Animations name a weight by its place or its target: morpher.weights[2], morpher.weights["smile"].
- (NSUInteger)scnx_weightOf:(NSString *)key {
    if (![key hasPrefix:@"weights["] || ![key hasSuffix:@"]"]) return NSNotFound;
    NSString *inside = [key substringWithRange:NSMakeRange(8, key.length - 9)];
    if ([inside hasPrefix:@"\""] || [inside hasPrefix:@"'"]) return inside.length > 2 ? [self scnx_indexOf:[inside substringWithRange:NSMakeRange(1, inside.length - 2)]] : NSNotFound;
    return inside.integerValue < 0 ? NSNotFound : (NSUInteger)inside.integerValue;
}
- (id)valueForUndefinedKey:(NSString *)key {
    NSUInteger index = [self scnx_weightOf:key];
    return index == NSNotFound ? [super valueForUndefinedKey:key] : @([self weightForTargetAtIndex:index]);
}
- (void)setValue:(id)value forUndefinedKey:(NSString *)key {
    NSUInteger index = [self scnx_weightOf:key];
    if (index == NSNotFound) [super setValue:value forUndefinedKey:key];
    else [self setWeight:[value doubleValue] forTargetAtIndex:index];
}
@end
