#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTexture.h>
#import <Metal/MTLCommandEncoder.h>
#import <Metal/MTLDataType.h>
#import <Metal/MTLTensor.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLIndexType : NSUInteger;
typedef enum MTLIndexType MTLIndexType;

/// How large numbers of vertices are.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLIndexType : NSUInteger {
    /// 16 bits without a sign.
    MTLIndexTypeUInt16 = 0,
    /// 32 bits without a sign.
    MTLIndexTypeUInt32 = 1
};
@class MTLArgument;
enum __attribute__((enum_extensibility(open))) MTLBindingType : NSInteger;
typedef enum MTLBindingType MTLBindingType;

/// The kinds of arguments.
enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLBindingType : NSInteger {
    /// Buffer.
    MTLBindingTypeBuffer = 0,
    /// Threadgroup memory.
    MTLBindingTypeThreadgroupMemory = 1,
    /// Texture.
    MTLBindingTypeTexture = 2,
    /// Sampler.
    MTLBindingTypeSampler = 3,
    /// Imageblock data.
    MTLBindingTypeImageblockData = 16,
    /// Imageblock.
    MTLBindingTypeImageblock = 17,
    /// Visible function table.
    MTLBindingTypeVisibleFunctionTable = 24,
    /// Primitive acceleration structure.
    MTLBindingTypePrimitiveAccelerationStructure = 25,
    /// Instance acceleration structure.
    MTLBindingTypeInstanceAccelerationStructure = 26,
    /// Intersection function table.
    MTLBindingTypeIntersectionFunctionTable = 27,
    /// Object payload.
    MTLBindingTypeObjectPayload = 34,
    /// Tensor.
    MTLBindingTypeTensor API_AVAILABLE(macos(26.0), ios(26.0)) = 37
};
enum __attribute__((enum_extensibility(open))) MTLArgumentType : NSUInteger;
typedef enum MTLArgumentType MTLArgumentType;

/// The kinds of arguments, the older way.
enum API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) MTLArgumentType : NSUInteger {
    /// Buffer.
    MTLArgumentTypeBuffer = 0,
    /// Threadgroup memory.
    MTLArgumentTypeThreadgroupMemory = 1,
    /// Texture.
    MTLArgumentTypeTexture = 2,
    /// Sampler.
    MTLArgumentTypeSampler = 3,
    /// Imageblock data.
    MTLArgumentTypeImageblockData API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 16,
    /// Imageblock.
    MTLArgumentTypeImageblock API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 17,
    /// Visible function table.
    MTLArgumentTypeVisibleFunctionTable API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 24,
    /// Primitive acceleration structure.
    MTLArgumentTypePrimitiveAccelerationStructure API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 25,
    /// Instance acceleration structure.
    MTLArgumentTypeInstanceAccelerationStructure API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 26,
    /// Intersection function table.
    MTLArgumentTypeIntersectionFunctionTable API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 27
};
enum __attribute__((enum_extensibility(open))) MTLBindingAccess : NSUInteger;
typedef enum MTLBindingAccess MTLBindingAccess;

/// What a function does with an argument.
enum MTLBindingAccess : NSUInteger {
    /// Read only.
    MTLBindingAccessReadOnly = 0,
    /// Read write.
    MTLBindingAccessReadWrite = 1,
    /// Write only.
    MTLBindingAccessWriteOnly = 2,
    /// ReadOnly, under an older name.
    MTLArgumentAccessReadOnly API_DEPRECATED("No longer supported.", macos(10.13, 14.0), ios(8.0, 17.0)) = MTLBindingAccessReadOnly,
    /// ReadWrite, under an older name.
    MTLArgumentAccessReadWrite API_DEPRECATED("No longer supported.", macos(10.13, 14.0), ios(8.0, 17.0)) = MTLBindingAccessReadWrite,
    /// WriteOnly, under an older name.
    MTLArgumentAccessWriteOnly API_DEPRECATED("No longer supported.", macos(10.13, 14.0), ios(8.0, 17.0)) = MTLBindingAccessWriteOnly
};
/// What a function does with an argument, under an older name.
typedef MTLBindingAccess MTLArgumentAccess API_DEPRECATED("No longer supported.", macos(10.11, 14.0), ios(8.0, 17.0));
@class MTLStructType;
@class MTLArrayType;
@class MTLTextureReferenceType;
@class MTLPointerType;
@class MTLTensorReferenceType;

/// A type in a shader.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLType : NSObject
/// The data type.
@property (readonly) MTLDataType dataType;
@end

/// A member of a struct in a shader.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLStructMember : NSObject
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The offset.
@property (readonly) NSUInteger offset;
/// The data type.
@property (readonly) MTLDataType dataType;
/// The struct, if it is one, or nil.
- (nullable MTLStructType *)structType;
/// The array, if it is one, or nil.
- (nullable MTLArrayType *)arrayType;
/// The texture, if it is one, or nil.
- (nullable MTLTextureReferenceType *)textureReferenceType API_AVAILABLE(macos(10.13), ios(11.0));
/// The pointer, if it is one, or nil.
- (nullable MTLPointerType *)pointerType API_AVAILABLE(macos(10.13), ios(11.0));
/// The tensor, if it is one, or nil.
- (nullable MTLTensorReferenceType *)tensorReferenceType API_AVAILABLE(macos(26.0), ios(26.0));
/// The argument index.
@property (readonly) NSUInteger argumentIndex API_AVAILABLE(ios(11.0), macos(10.13));
@end

/// A struct in a shader.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLStructType : MTLType
/// The members.
@property (readonly) NSArray<MTLStructMember *> * _Nonnull members;
/// The member with a name, or nil.
- (nullable MTLStructMember *)memberByName:(nonnull NSString *)name;
@end

/// An array in a shader.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLArrayType : MTLType
/// The element type.
@property (readonly) MTLDataType elementType;
/// The array length.
@property (readonly) NSUInteger arrayLength;
/// The stride.
@property (readonly) NSUInteger stride;
/// How many bytes from one to the next: argument index.
@property (readonly) NSUInteger argumentIndexStride API_AVAILABLE(ios(11.0), macos(10.13));
/// What it is made of, if that is a struct, or nil.
- (nullable MTLStructType *)elementStructType;
/// What it is made of, if that is an array, or nil.
- (nullable MTLArrayType *)elementArrayType;
/// What it is made of, if that is a texture reference, or nil.
- (nullable MTLTextureReferenceType *)elementTextureReferenceType API_AVAILABLE(macos(10.13), ios(11.0));
/// What it is made of, if that is a pointer, or nil.
- (nullable MTLPointerType *)elementPointerType API_AVAILABLE(macos(10.13), ios(11.0));
/// What it is made of, if that is a tensor reference, or nil.
- (nullable MTLTensorReferenceType *)elementTensorReferenceType API_AVAILABLE(macos(26.0), ios(26.0));
@end

/// A pointer in a shader.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLPointerType : MTLType
/// The element type.
@property (readonly) MTLDataType elementType;
/// The access.
@property (readonly) MTLBindingAccess access;
/// The alignment.
@property (readonly) NSUInteger alignment;
/// The data size.
@property (readonly) NSUInteger dataSize;
/// Whether this is so: element is argument buffer.
@property (readonly) BOOL elementIsArgumentBuffer API_AVAILABLE(ios(11.0), macos(10.13));
/// What it is made of, if that is a struct, or nil.
- (nullable MTLStructType *)elementStructType API_AVAILABLE(macos(10.13), ios(11.0));
/// What it is made of, if that is an array, or nil.
- (nullable MTLArrayType *)elementArrayType API_AVAILABLE(macos(10.13), ios(11.0));
@end

/// A texture in a shader's struct.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLTextureReferenceType : MTLType
/// The texture data type.
@property (readonly) MTLDataType textureDataType;
/// The texture type.
@property (readonly) MTLTextureType textureType;
/// The access.
@property (readonly) MTLBindingAccess access;
/// Whether it has depths.
@property (readonly) BOOL isDepthTexture;
@end

/// A further plane of a tensor in a shader.
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorAuxiliaryPlaneType : NSObject
/// The data type.
@property (readonly) MTLTensorDataType dataType;
/// The block factors.
@property (readonly) MTLTensorExtents * _Nonnull blockFactors;
/// The plane type.
@property (readonly) MTLTensorPlaneType planeType;
@end

/// A tensor in a shader's struct.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTensorReferenceType : MTLType
/// The tensor data type.
@property (readonly) MTLTensorDataType tensorDataType;
/// The index type.
@property (readonly) MTLDataType indexType;
/// The dimensions.
@property (readonly, nullable) MTLTensorExtents *dimensions;
/// The auxiliary planes.
@property (readonly) NSArray<MTLTensorAuxiliaryPlaneType *> * _Nonnull auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
/// The access.
@property (readonly) MTLBindingAccess access;
@end

/// An argument of a function, the older way.
__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0))
@interface MTLArgument : NSObject
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The type.
@property (readonly) MTLArgumentType type;
/// The access.
@property (readonly) MTLBindingAccess access;
/// The index.
@property (readonly) NSUInteger index;
/// Whether the function uses it.
@property (readonly, getter=isActive) BOOL active;
/// The buffer alignment.
@property (readonly) NSUInteger bufferAlignment;
/// The buffer data size.
@property (readonly) NSUInteger bufferDataSize;
/// The buffer data type.
@property (readonly) MTLDataType bufferDataType;
/// The buffer struct type.
@property (readonly, nullable) MTLStructType *bufferStructType;
/// The buffer pointer type.
@property (readonly, nullable) MTLPointerType *bufferPointerType API_AVAILABLE(ios(11.0), macos(10.13));
/// The threadgroup memory alignment.
@property (readonly) NSUInteger threadgroupMemoryAlignment;
/// The threadgroup memory data size.
@property (readonly) NSUInteger threadgroupMemoryDataSize;
/// The texture type.
@property (readonly) MTLTextureType textureType;
/// The texture data type.
@property (readonly) MTLDataType textureDataType;
/// Whether it has depths.
@property (readonly) BOOL isDepthTexture API_AVAILABLE(ios(10.0), macos(10.12));
/// The array length.
@property (readonly) NSUInteger arrayLength API_AVAILABLE(ios(10.0), macos(10.13));
@end

/// An argument of a function.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
NS_SWIFT_SENDABLE
@protocol MTLBinding <NSObject>
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The type.
@property (readonly) MTLBindingType type;
/// The access.
@property (readonly) MTLBindingAccess access;
/// The index.
@property (readonly) NSUInteger index;
/// Whether the function uses it.
@property (readonly, getter=isUsed) BOOL used;
/// Whether it is an argument.
@property (readonly, getter=isArgument) BOOL argument;
@end

/// An argument that is a buffer.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLBufferBinding <MTLBinding>
/// The buffer alignment.
@property (readonly) NSUInteger bufferAlignment;
/// The buffer data size.
@property (readonly) NSUInteger bufferDataSize;
/// The buffer data type.
@property (readonly) MTLDataType bufferDataType;
/// The buffer struct type.
@property (readonly, nullable) MTLStructType *bufferStructType;
/// The buffer pointer type.
@property (readonly, nullable) MTLPointerType *bufferPointerType;
@end

/// An argument that is memory of a threadgroup.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLThreadgroupBinding <MTLBinding>
/// The threadgroup memory alignment.
@property (readonly) NSUInteger threadgroupMemoryAlignment;
/// The threadgroup memory data size.
@property (readonly) NSUInteger threadgroupMemoryDataSize;
@end

/// An argument that is a texture.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLTextureBinding <MTLBinding>
/// The texture type.
@property (readonly) MTLTextureType textureType;
/// The texture data type.
@property (readonly) MTLDataType textureDataType;
/// Whether it has depths.
@property (readonly, getter=isDepthTexture) BOOL depthTexture;
/// The array length.
@property (readonly) NSUInteger arrayLength;
@end

/// An argument that goes from objects to meshes.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLObjectPayloadBinding <MTLBinding>
/// The object payload alignment.
@property (readonly) NSUInteger objectPayloadAlignment;
/// The object payload data size.
@property (readonly) NSUInteger objectPayloadDataSize;
@end

/// An argument that is a tensor.
__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLTensorBinding <MTLBinding>
/// The tensor data type.
@property (readonly) MTLTensorDataType tensorDataType;
/// The index type.
@property (readonly) MTLDataType indexType;
/// The dimensions.
@property (readonly, nullable) MTLTensorExtents *dimensions;
/// The auxiliary planes.
@property (readonly) NSArray<MTLTensorAuxiliaryPlaneType *> * _Nonnull auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
@end

#ifdef __cplusplus
}
#endif
