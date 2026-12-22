// What libraries and functions are made with.
#import "Internal.h"

@implementation MTLBinaryArchiveDescriptor
MTL_VALUE
@end

@implementation MTLFunctionDescriptor
MTL_VALUE
+ (MTLFunctionDescriptor *)functionDescriptor { return [self new]; }
@end

@implementation MTLIntersectionFunctionDescriptor
@end

@implementation MTLStitchedLibraryDescriptor
MTL_COPYING
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _binaryArchives = @[];
    return self;
}
@end

@implementation MTLCompileOptions
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _fastMathEnabled = YES;
    _mathMode = MTLMathModeFast;
    _languageVersion = MTLLanguageVersion4_1;
    return self;
}
// The math mode follows this, but this does not follow the math mode.
- (void)setFastMathEnabled:(BOOL)fastMathEnabled {
    _fastMathEnabled = fastMathEnabled;
    _mathMode = fastMathEnabled ? MTLMathModeFast : MTLMathModeSafe;
}
@end

@implementation MTLFunctionStitchingAttributeAlwaysInline
@end

@implementation MTLFunctionStitchingInputNode
MTL_VALUE
- (instancetype)initWithArgumentIndex:(NSUInteger)argument {
    if (!(self = [super init])) return nil;
    _argumentIndex = argument;
    return self;
}
@end

@implementation MTLFunctionStitchingFunctionNode
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _controlDependencies = @[];
    return self;
}
- (instancetype)initWithName:(NSString *)name arguments:(NSArray<id<MTLFunctionStitchingNode>> *)arguments controlDependencies:(NSArray<MTLFunctionStitchingFunctionNode *> *)controlDependencies {
    if (!(self = [super init])) return nil;
    _name = [name copy];
    _arguments = [arguments copy];
    _controlDependencies = [controlDependencies copy];
    return self;
}
@end

@implementation MTLFunctionStitchingGraph
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _nodes = @[];
    _attributes = @[];
    return self;
}
- (instancetype)initWithFunctionName:(NSString *)functionName nodes:(NSArray<MTLFunctionStitchingFunctionNode *> *)nodes outputNode:(MTLFunctionStitchingFunctionNode *)outputNode attributes:(NSArray<id<MTLFunctionStitchingAttribute>> *)attributes {
    if (!(self = [super init])) return nil;
    _functionName = [functionName copy];
    _nodes = [nodes copy];
    _outputNode = outputNode;
    _attributes = [attributes copy];
    return self;
}
@end

/// A function constant's index or name.
static id Key(NSString *name, NSUInteger index) { return name ? [name copy] : @(index); }

@implementation MTLFunctionConstantValues {
    // Each value's bytes, then its type.
    NSMutableDictionary<id, NSArray *> *_values;
}
MTL_VALUE
- (instancetype)init {
    if ((self = [super init])) _values = [NSMutableDictionary dictionary];
    return self;
}
- (void)_setValue:(const void *)value type:(MTLDataType)type key:(id)key {
    _values[key] = @[[NSData dataWithBytes:value length:MTLConstantLength(type)], @(type)];
}
- (void)setConstantValue:(const void *)value type:(MTLDataType)type atIndex:(NSUInteger)index { [self _setValue:value type:type key:Key(nil, index)]; }
- (void)setConstantValue:(const void *)value type:(MTLDataType)type withName:(NSString *)name { [self _setValue:value type:type key:Key(name, 0)]; }
- (void)setConstantValues:(const void *)values type:(MTLDataType)type withRange:(NSRange)range {
    NSUInteger length = MTLConstantLength(type);
    for (NSUInteger index = 0; index < range.length; index++) {
        [self _setValue:(const char *)values + index * length type:type key:Key(nil, range.location + index)];
    }
}
- (void)reset { [_values removeAllObjects]; }
- (void)_enumerateConstants:(void (^NS_NOESCAPE)(NSString *, NSUInteger, MTLDataType, NSData *))block {
    [_values enumerateKeysAndObjectsUsingBlock:^(id key, NSArray *value, BOOL *stop) {
        BOOL named = [key isKindOfClass:NSString.class];
        block(named ? key : nil, named ? 0 : [key unsignedIntegerValue], [value[1] unsignedIntegerValue], value[0]);
    }];
}
@end
