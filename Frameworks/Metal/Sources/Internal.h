#import <Metal/Metal.h>
#import <objc/runtime.h>
#include <float.h>

// Classes and methods that only other platforms have are in the Mac's library too.
#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wnullability-completeness"

#define HIDDEN __attribute__((visibility("hidden")))

#pragma mark Values

// Most of the classes here only keep what they are given. These work on an object's instance variables.

/// A new object of the same class with the same values. Descriptors inside it are copied too.
extern HIDDEN id MTLValueCopy(id object) NS_RETURNS_RETAINED;
extern HIDDEN BOOL MTLValueEqual(id object, id other);
extern HIDDEN NSUInteger MTLValueHash(id object);
/// Gives the object the values that a new one has.
extern HIDDEN void MTLValueReset(id object);

#define MTL_COPYING \
    - (id)copyWithZone:(NSZone *)zone { return MTLValueCopy(self); }
#define MTL_EQUALITY \
    - (BOOL)isEqual:(id)object { return MTLValueEqual(self, object); } \
    - (NSUInteger)hash { return MTLValueHash(self); }
#define MTL_VALUE MTL_COPYING MTL_EQUALITY

/// An array of a fixed number of descriptors, each made when it is first asked for. It needs an instance variable
/// NSMutableDictionary<NSNumber *, Element *> *_elements.
#define MTL_ELEMENTS(Element, limit) \
    - (Element *)objectAtIndexedSubscript:(NSUInteger)index { \
        MTLCheckIndex(self, _cmd, index, limit); \
        Element *element = _elements[@(index)]; \
        if (element) return element; \
        if (!_elements) _elements = [NSMutableDictionary dictionary]; \
        return _elements[@(index)] = [Element new]; \
    } \
    - (void)setObject:(Element *)element atIndexedSubscript:(NSUInteger)index { \
        MTLCheckIndex(self, _cmd, index, limit); \
        if (!_elements) _elements = [NSMutableDictionary dictionary]; \
        _elements[@(index)] = [element copy]; \
    } \
    - (NSDictionary *)_metalElements { return _elements ?: @{}; }

/// Raises for an index that is past the end.
extern HIDDEN void MTLCheckIndex(id object, SEL selector, NSUInteger index, NSUInteger limit);

@protocol MTLElementContainer
/// The elements that were asked for or set, by index.
- (NSDictionary *)_metalElements;
@end

#pragma mark The private module

extern HIDDEN NSUInteger MTLMipmapLevels(NSUInteger width, NSUInteger height, NSUInteger depth);
/// The bytes of a region of a texture in memory, whose rows are so far apart.
extern HIDDEN NSUInteger MTLTransferLength(MTLPixelFormat format, NSUInteger width, NSUInteger height, NSUInteger depth, NSUInteger bytesPerRow, NSUInteger bytesPerImage);
/// About how many bytes a texture takes.
extern HIDDEN NSUInteger MTLTextureLength(MTLTextureType type, MTLPixelFormat format, NSUInteger width, NSUInteger height, NSUInteger depth, NSUInteger levels, NSUInteger samples, NSUInteger length);
/// The bytes of a function constant's value, or 0 for a type that has none.
extern HIDDEN NSUInteger MTLConstantLength(MTLDataType type);
/// The family that a feature set stands for, or 0.
extern HIDDEN NSInteger MTLFamilyOfFeatureSet(NSUInteger featureSet);

/// A value that only its setter changes, and what waits for it.
extern HIDDEN id MTLSignalCreate(void) NS_RETURNS_RETAINED;
extern HIDDEN uint64_t MTLSignalGetValue(id signal);
extern HIDDEN void MTLSignalSetValue(id signal, uint64_t value);
/// The block is called with the value once it is at least this one, at once if it is already.
extern HIDDEN void MTLSignalNotify(id signal, uint64_t value, void (^block)(uint64_t reached));
extern HIDDEN BOOL MTLSignalWait(id signal, uint64_t value, uint64_t milliseconds);

#pragma mark Values that the public headers only let programs read

@interface MTLType ()
@property (nonatomic, readwrite) MTLDataType dataType;
@end

@interface MTLStructMember ()
@property (nonatomic, readwrite, nonnull) NSString *name;
@property (nonatomic, readwrite) NSUInteger offset, argumentIndex;
@property (nonatomic, readwrite) MTLDataType dataType;
@property (nonatomic, nullable, setter=_setMetalType:) MTLType *_metalType;
@end

@interface MTLStructType ()
@property (nonatomic, readwrite, nonnull) NSArray<MTLStructMember *> *members;
@end

@interface MTLArrayType ()
@property (nonatomic, readwrite) MTLDataType elementType;
@property (nonatomic, readwrite) NSUInteger arrayLength, stride, argumentIndexStride;
@property (nonatomic, nullable, setter=_setMetalType:) MTLType *_metalType;
@end

@interface MTLRenderPipelineReflection ()
@property (nonatomic, readwrite, nonnull) NSArray<id<MTLBinding>> *vertexBindings, *fragmentBindings;
@end

@interface MTLComputePipelineReflection ()
@property (nonatomic, readwrite, nonnull) NSArray<id<MTLBinding>> *bindings;
@end

@interface MTLVertexAttribute ()
@property (nonatomic, readwrite, nullable) NSString *name;
@property (nonatomic, readwrite) NSUInteger attributeIndex;
@property (nonatomic, readwrite) MTLDataType attributeType;
@property (nonatomic, readwrite, getter=isActive) BOOL active;
@property (nonatomic, readwrite, getter=isPatchData) BOOL patchData;
@property (nonatomic, readwrite, getter=isPatchControlPointData) BOOL patchControlPointData;
@end

@interface MTLAttribute ()
@property (nonatomic, readwrite, nullable) NSString *name;
@property (nonatomic, readwrite) NSUInteger attributeIndex;
@property (nonatomic, readwrite) MTLDataType attributeType;
@property (nonatomic, readwrite, getter=isActive) BOOL active;
@property (nonatomic, readwrite, getter=isPatchData) BOOL patchData;
@property (nonatomic, readwrite, getter=isPatchControlPointData) BOOL patchControlPointData;
@end

/// One of a function's constants: a value for an index, or for a name.
@interface MTLFunctionConstantValues ()
- (void)_enumerateConstants:(void (^NS_NOESCAPE)(NSString *_Nullable name, NSUInteger index, MTLDataType type, NSData *_Nonnull value))block;
@end

/// Where each of a pixel's samples is by default, x then y. There are positions for 1, 2, 4, 8 and 16 samples.
extern HIDDEN BOOL MTLStandardSamplePositions(NSUInteger count, float *positions);

#pragma mark Handles

@interface MTLSharedEventHandle ()
- (id)_metalSignal;
- (void)_setMetalSignal:(id)signal label:(NSString *)label;
@end
@interface MTLSharedTextureHandle ()
@property (readonly) id<MTLTexture> _metalTexture;
- (void)_setMetalTexture:(id<MTLTexture>)texture;
@end

extern HIDDEN MTLSharedEventHandle *MTLMakeEventHandle(id signal, NSString *label) NS_RETURNS_RETAINED;
extern HIDDEN id MTLSignalOfHandle(MTLSharedEventHandle *handle);
extern HIDDEN MTLSharedTextureHandle *MTLMakeTextureHandle(id<MTLTexture> texture) NS_RETURNS_RETAINED;
extern HIDDEN id<MTLTexture> MTLTextureOfHandle(MTLSharedTextureHandle *handle);
extern HIDDEN MTLArchitecture *MTLMakeArchitecture(NSString *name);

@interface MTLArchitecture ()
@property (readwrite, nonnull) NSString *name;
@end
