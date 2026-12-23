// What a pipeline's functions take, read from the platform library's tables, which refer to each other by index.
#import "Objects.h"

@implementation MTLType
MTL_EQUALITY
@end

@implementation MTLPointerType
- (MTLStructType *)elementStructType { return nil; }
- (MTLArrayType *)elementArrayType { return nil; }
@end
@implementation MTLTextureReferenceType
@end
@implementation MTLTensorReferenceType
@end
@implementation MTLTensorAuxiliaryPlaneType
@end

/// The type, if it is of the class.
static id Typed(MTLType *type, Class class) { return [type isKindOfClass:class] ? type : nil; }

@implementation MTLStructMember
MTL_EQUALITY
@synthesize _metalType = _metalType;
- (MTLStructType *)structType { return Typed(_metalType, MTLStructType.class); }
- (MTLArrayType *)arrayType { return Typed(_metalType, MTLArrayType.class); }
- (MTLTextureReferenceType *)textureReferenceType { return Typed(_metalType, MTLTextureReferenceType.class); }
- (MTLPointerType *)pointerType { return Typed(_metalType, MTLPointerType.class); }
- (MTLTensorReferenceType *)tensorReferenceType { return Typed(_metalType, MTLTensorReferenceType.class); }
@end

@implementation MTLStructType
- (instancetype)init {
    if (!(self = [super init])) return nil;
    self.dataType = MTLDataTypeStruct;
    return self;
}
- (MTLStructMember *)memberByName:(NSString *)name {
    for (MTLStructMember *member in _members) if ([member.name isEqualToString:name]) return member;
    return nil;
}
@end

@implementation MTLArrayType
@synthesize _metalType = _metalType;
- (instancetype)init {
    if ((self = [super init])) self.dataType = MTLDataTypeArray;
    return self;
}
- (MTLStructType *)elementStructType { return Typed(_metalType, MTLStructType.class); }
- (MTLArrayType *)elementArrayType { return Typed(_metalType, MTLArrayType.class); }
- (MTLTextureReferenceType *)elementTextureReferenceType { return Typed(_metalType, MTLTextureReferenceType.class); }
- (MTLPointerType *)elementPointerType { return Typed(_metalType, MTLPointerType.class); }
- (MTLTensorReferenceType *)elementTensorReferenceType { return Typed(_metalType, MTLTensorReferenceType.class); }
@end

/// An argument is a binding too, of whichever kind it is.
@interface MTLArgument () <MTLBufferBinding, MTLTextureBinding, MTLThreadgroupBinding>
@end

@implementation MTLArgument {
    TKPMetal_argument _values;
}
@synthesize name = _name, bufferStructType = _bufferStructType;
- (instancetype)_initWithName:(NSString *)name values:(TKPMetal_argument)values structType:(MTLStructType *)structType {
    if (!(self = [super init])) return nil;
    _name = name;
    _values = values;
    _values.name = NULL;
    _bufferStructType = structType;
    return self;
}
- (MTLArgumentType)type { return (MTLArgumentType)_values.binding_type; }
- (MTLBindingAccess)access { return _values.access; }
- (NSUInteger)index { return _values.index; }
- (BOOL)isActive { return _values.active; }
- (BOOL)isUsed { return _values.active; }
- (BOOL)isArgument { return _values.is_argument; }
- (NSUInteger)bufferAlignment { return _values.buffer_alignment; }
- (NSUInteger)bufferDataSize { return _values.buffer_data_size; }
- (MTLDataType)bufferDataType { return _values.buffer_data_type; }
- (MTLPointerType *)bufferPointerType { return nil; }
- (NSUInteger)threadgroupMemoryAlignment { return _values.threadgroup_alignment; }
- (NSUInteger)threadgroupMemoryDataSize { return _values.threadgroup_data_size; }
- (MTLTextureType)textureType { return _values.texture_type; }
- (MTLDataType)textureDataType { return _values.texture_data_type; }
- (BOOL)isDepthTexture { return _values.is_depth_texture; }
- (NSUInteger)arrayLength { return _values.array_length; }
@end

static MTLArrayType *ArrayType(const TKPMetal_reflection *tables, int64_t index, int depth);

/// Types can't contain themselves, but a broken table could say so: nothing is nested this deep.
enum { DeepestType = 32 };

static MTLStructType *StructType(const TKPMetal_reflection *tables, int64_t index, int depth) {
    if (index < 0 || index >= tables->struct_count || depth > DeepestType) return nil;
    NSMutableArray *members = [NSMutableArray array];
    TKPMetal_struct entry = tables->structs[index];
    for (uint64_t place = entry.first_member; place < tables->member_count && place - entry.first_member < entry.member_count; place++) {
        TKPMetal_struct_member values = tables->members[place];
        MTLStructMember *member = [MTLStructMember new];
        member.name = (values.name ? @(values.name) : nil) ?: @"";
        member.offset = values.offset;
        member.dataType = values.data_type;
        member.argumentIndex = values.argument_index;
        member._metalType = StructType(tables, values.struct_type, depth + 1) ?: ArrayType(tables, values.array_type, depth + 1);
        [members addObject:member];
    }
    MTLStructType *type = [MTLStructType new];
    type.members = members;
    return type;
}

static MTLArrayType *ArrayType(const TKPMetal_reflection *tables, int64_t index, int depth) {
    if (index < 0 || index >= tables->array_count || depth > DeepestType) return nil;
    TKPMetal_array_type values = tables->arrays[index];
    MTLArrayType *type = [MTLArrayType new];
    type.elementType = values.element_type;
    type.arrayLength = values.array_length;
    type.stride = values.stride;
    type.argumentIndexStride = values.argument_index_stride;
    type._metalType = StructType(tables, values.element_struct, depth + 1) ?: ArrayType(tables, values.element_array, depth + 1);
    return type;
}

NSArray<id<MTLBinding>> *MTLBindingsOf(const TKPMetal_reflection *tables, const TKPMetal_argument *arguments, size_t count) {
    NSMutableArray *bindings = [NSMutableArray array];
    for (size_t index = 0; index < count; index++) {
        NSString *name = (arguments[index].name ? @(arguments[index].name) : nil) ?: @"";
        [bindings addObject:[[MTLArgument alloc] _initWithName:name values:arguments[index] structType:StructType(tables, arguments[index].buffer_struct, 0)]];
    }
    return bindings;
}

@implementation MTLRenderPipelineReflection
- (instancetype)init {
    if ((self = [super init])) _vertexBindings = _fragmentBindings = @[];
    return self;
}
- (NSArray<id<MTLBinding>> *)tileBindings { return @[]; }
- (NSArray<id<MTLBinding>> *)objectBindings { return @[]; }
- (NSArray<id<MTLBinding>> *)meshBindings { return @[]; }
- (NSArray<MTLArgument *> *)vertexArguments { return (NSArray *)_vertexBindings; }
- (NSArray<MTLArgument *> *)fragmentArguments { return (NSArray *)_fragmentBindings; }
- (NSArray<MTLArgument *> *)tileArguments { return @[]; }
@end

@implementation MTLComputePipelineReflection
- (instancetype)init {
    if ((self = [super init])) _bindings = @[];
    return self;
}
- (NSArray<MTLArgument *> *)arguments { return (NSArray *)_bindings; }
@end

@implementation MTL4MachineLearningPipelineReflection
@end

@implementation MTLFunctionReflection
@end

@implementation MTLVertexAttribute
@end
@implementation MTLAttribute
@end
@implementation MTLFunctionConstant
@end

@implementation MTLArchitecture
MTL_COPYING
@end

MTLArchitecture *MTLMakeArchitecture(NSString *name) {
    MTLArchitecture *architecture = [MTLArchitecture new];
    architecture.name = name;
    return architecture;
}
