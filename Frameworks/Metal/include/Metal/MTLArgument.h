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

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLIndexType : NSUInteger {
    MTLIndexTypeUInt16 = 0,
    MTLIndexTypeUInt32 = 1
};
@class MTLArgument;
enum __attribute__((enum_extensibility(open))) MTLBindingType : NSInteger;
typedef enum MTLBindingType MTLBindingType;

enum API_AVAILABLE(macos(11.0), ios(14.0)) MTLBindingType : NSInteger {
    MTLBindingTypeBuffer = 0,
    MTLBindingTypeThreadgroupMemory = 1,
    MTLBindingTypeTexture = 2,
    MTLBindingTypeSampler = 3,
    MTLBindingTypeImageblockData = 16,
    MTLBindingTypeImageblock = 17,
    MTLBindingTypeVisibleFunctionTable = 24,
    MTLBindingTypePrimitiveAccelerationStructure = 25,
    MTLBindingTypeInstanceAccelerationStructure = 26,
    MTLBindingTypeIntersectionFunctionTable = 27,
    MTLBindingTypeObjectPayload = 34,
    MTLBindingTypeTensor API_AVAILABLE(macos(26.0), ios(26.0)) = 37
};
enum __attribute__((enum_extensibility(open))) MTLArgumentType : NSUInteger;
typedef enum MTLArgumentType MTLArgumentType;

enum API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) MTLArgumentType : NSUInteger {
    MTLArgumentTypeBuffer = 0,
    MTLArgumentTypeThreadgroupMemory = 1,
    MTLArgumentTypeTexture = 2,
    MTLArgumentTypeSampler = 3,
    MTLArgumentTypeImageblockData API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 16,
    MTLArgumentTypeImageblock API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(11.0), tvos(14.5)) = 17,
    MTLArgumentTypeVisibleFunctionTable API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 24,
    MTLArgumentTypePrimitiveAccelerationStructure API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 25,
    MTLArgumentTypeInstanceAccelerationStructure API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 26,
    MTLArgumentTypeIntersectionFunctionTable API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) = 27
};
enum __attribute__((enum_extensibility(open))) MTLBindingAccess : NSUInteger;
typedef enum MTLBindingAccess MTLBindingAccess;

enum MTLBindingAccess : NSUInteger {
    MTLBindingAccessReadOnly = 0,
    MTLBindingAccessReadWrite = 1,
    MTLBindingAccessWriteOnly = 2,
    MTLArgumentAccessReadOnly API_DEPRECATED("No longer supported.", macos(10.13, 14.0), ios(8.0, 17.0)) = MTLBindingAccessReadOnly,
    MTLArgumentAccessReadWrite API_DEPRECATED("No longer supported.", macos(10.13, 14.0), ios(8.0, 17.0)) = MTLBindingAccessReadWrite,
    MTLArgumentAccessWriteOnly API_DEPRECATED("No longer supported.", macos(10.13, 14.0), ios(8.0, 17.0)) = MTLBindingAccessWriteOnly
};
typedef MTLBindingAccess MTLArgumentAccess API_DEPRECATED("No longer supported.", macos(10.11, 14.0), ios(8.0, 17.0));
@class MTLStructType;
@class MTLArrayType;
@class MTLTextureReferenceType;
@class MTLPointerType;
@class MTLTensorReferenceType;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLType : NSObject
@property (readonly) MTLDataType dataType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLStructMember : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) NSUInteger offset;
@property (readonly) MTLDataType dataType;
- (nullable MTLStructType *)structType;
- (nullable MTLArrayType *)arrayType;
- (nullable MTLTextureReferenceType *)textureReferenceType API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable MTLPointerType *)pointerType API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable MTLTensorReferenceType *)tensorReferenceType API_AVAILABLE(macos(26.0), ios(26.0));
@property (readonly) NSUInteger argumentIndex API_AVAILABLE(ios(11.0), macos(10.13));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLStructType : MTLType
@property (readonly) NSArray<MTLStructMember *> * _Nonnull members;
- (nullable MTLStructMember *)memberByName:(nonnull NSString *)name;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLArrayType : MTLType
@property (readonly) MTLDataType elementType;
@property (readonly) NSUInteger arrayLength;
@property (readonly) NSUInteger stride;
@property (readonly) NSUInteger argumentIndexStride API_AVAILABLE(ios(11.0), macos(10.13));
- (nullable MTLStructType *)elementStructType;
- (nullable MTLArrayType *)elementArrayType;
- (nullable MTLTextureReferenceType *)elementTextureReferenceType API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable MTLPointerType *)elementPointerType API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable MTLTensorReferenceType *)elementTensorReferenceType API_AVAILABLE(macos(26.0), ios(26.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLPointerType : MTLType
@property (readonly) MTLDataType elementType;
@property (readonly) MTLBindingAccess access;
@property (readonly) NSUInteger alignment;
@property (readonly) NSUInteger dataSize;
@property (readonly) BOOL elementIsArgumentBuffer API_AVAILABLE(ios(11.0), macos(10.13));
- (nullable MTLStructType *)elementStructType API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable MTLArrayType *)elementArrayType API_AVAILABLE(macos(10.13), ios(11.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0))
@interface MTLTextureReferenceType : MTLType
@property (readonly) MTLDataType textureDataType;
@property (readonly) MTLTextureType textureType;
@property (readonly) MTLBindingAccess access;
@property (readonly) BOOL isDepthTexture;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorAuxiliaryPlaneType : NSObject
@property (readonly) MTLTensorDataType dataType;
@property (readonly) MTLTensorExtents * _Nonnull blockFactors;
@property (readonly) MTLTensorPlaneType planeType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTensorReferenceType : MTLType
@property (readonly) MTLTensorDataType tensorDataType;
@property (readonly) MTLDataType indexType;
@property (readonly, nullable) MTLTensorExtents *dimensions;
@property (readonly) NSArray<MTLTensorAuxiliaryPlaneType *> * _Nonnull auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
@property (readonly) MTLBindingAccess access;
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0))
@interface MTLArgument : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) MTLArgumentType type;
@property (readonly) MTLBindingAccess access;
@property (readonly) NSUInteger index;
@property (readonly, getter=isActive) BOOL active;
@property (readonly) NSUInteger bufferAlignment;
@property (readonly) NSUInteger bufferDataSize;
@property (readonly) MTLDataType bufferDataType;
@property (readonly, nullable) MTLStructType *bufferStructType;
@property (readonly, nullable) MTLPointerType *bufferPointerType API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly) NSUInteger threadgroupMemoryAlignment;
@property (readonly) NSUInteger threadgroupMemoryDataSize;
@property (readonly) MTLTextureType textureType;
@property (readonly) MTLDataType textureDataType;
@property (readonly) BOOL isDepthTexture API_AVAILABLE(ios(10.0), macos(10.12));
@property (readonly) NSUInteger arrayLength API_AVAILABLE(ios(10.0), macos(10.13));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLBinding <NSObject>
@property (readonly) NSString * _Nonnull name;
@property (readonly) MTLBindingType type;
@property (readonly) MTLBindingAccess access;
@property (readonly) NSUInteger index;
@property (readonly, getter=isUsed) BOOL used;
@property (readonly, getter=isArgument) BOOL argument;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLBufferBinding <MTLBinding>
@property (readonly) NSUInteger bufferAlignment;
@property (readonly) NSUInteger bufferDataSize;
@property (readonly) MTLDataType bufferDataType;
@property (readonly, nullable) MTLStructType *bufferStructType;
@property (readonly, nullable) MTLPointerType *bufferPointerType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLThreadgroupBinding <MTLBinding>
@property (readonly) NSUInteger threadgroupMemoryAlignment;
@property (readonly) NSUInteger threadgroupMemoryDataSize;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLTextureBinding <MTLBinding>
@property (readonly) MTLTextureType textureType;
@property (readonly) MTLDataType textureDataType;
@property (readonly, getter=isDepthTexture) BOOL depthTexture;
@property (readonly) NSUInteger arrayLength;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0))
@protocol MTLObjectPayloadBinding <MTLBinding>
@property (readonly) NSUInteger objectPayloadAlignment;
@property (readonly) NSUInteger objectPayloadDataSize;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLTensorBinding <MTLBinding>
@property (readonly) MTLTensorDataType tensorDataType;
@property (readonly) MTLDataType indexType;
@property (readonly, nullable) MTLTensorExtents *dimensions;
@property (readonly) NSArray<MTLTensorAuxiliaryPlaneType *> * _Nonnull auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
@end

#ifdef __cplusplus
}
#endif
