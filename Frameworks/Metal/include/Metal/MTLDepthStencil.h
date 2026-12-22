#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLCompareFunction : NSUInteger;
typedef enum MTLCompareFunction MTLCompareFunction;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCompareFunction : NSUInteger {
    MTLCompareFunctionNever = 0,
    MTLCompareFunctionLess = 1,
    MTLCompareFunctionEqual = 2,
    MTLCompareFunctionLessEqual = 3,
    MTLCompareFunctionGreater = 4,
    MTLCompareFunctionNotEqual = 5,
    MTLCompareFunctionGreaterEqual = 6,
    MTLCompareFunctionAlways = 7
};
enum __attribute__((enum_extensibility(open))) MTLStencilOperation : NSUInteger;
typedef enum MTLStencilOperation MTLStencilOperation;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLStencilOperation : NSUInteger {
    MTLStencilOperationKeep = 0,
    MTLStencilOperationZero = 1,
    MTLStencilOperationReplace = 2,
    MTLStencilOperationIncrementClamp = 3,
    MTLStencilOperationDecrementClamp = 4,
    MTLStencilOperationInvert = 5,
    MTLStencilOperationIncrementWrap = 6,
    MTLStencilOperationDecrementWrap = 7
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLStencilDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLCompareFunction stencilCompareFunction;
@property (nonatomic) MTLStencilOperation stencilFailureOperation;
@property (nonatomic) MTLStencilOperation depthFailureOperation;
@property (nonatomic) MTLStencilOperation depthStencilPassOperation;
@property (nonatomic) uint32_t readMask;
@property (nonatomic) uint32_t writeMask;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLDepthStencilDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLCompareFunction depthCompareFunction;
@property (getter=isDepthWriteEnabled, nonatomic) BOOL depthWriteEnabled;
@property (copy, nonatomic, null_resettable) MTLStencilDescriptor *frontFaceStencil;
@property (copy, nonatomic, null_resettable) MTLStencilDescriptor *backFaceStencil;
@property (copy, nonatomic, nullable) NSString *label;
@end

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLDepthStencilState <NSObject>
@property (readonly, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif
