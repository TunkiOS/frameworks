#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLDepthStencil.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLSamplerMinMagFilter : NSUInteger;
typedef enum MTLSamplerMinMagFilter MTLSamplerMinMagFilter;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLSamplerMinMagFilter : NSUInteger {
    MTLSamplerMinMagFilterNearest = 0,
    MTLSamplerMinMagFilterLinear = 1
};
enum __attribute__((enum_extensibility(open))) MTLSamplerMipFilter : NSUInteger;
typedef enum MTLSamplerMipFilter MTLSamplerMipFilter;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLSamplerMipFilter : NSUInteger {
    MTLSamplerMipFilterNotMipmapped = 0,
    MTLSamplerMipFilterNearest = 1,
    MTLSamplerMipFilterLinear = 2
};
enum __attribute__((enum_extensibility(open))) MTLSamplerAddressMode : NSUInteger;
typedef enum MTLSamplerAddressMode MTLSamplerAddressMode;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLSamplerAddressMode : NSUInteger {
    MTLSamplerAddressModeClampToEdge = 0,
    MTLSamplerAddressModeMirrorClampToEdge API_AVAILABLE(macos(10.11), ios(14.0), tvos(16.0)) = 1,
    MTLSamplerAddressModeRepeat = 2,
    MTLSamplerAddressModeMirrorRepeat = 3,
    MTLSamplerAddressModeClampToZero = 4,
    MTLSamplerAddressModeClampToBorderColor API_AVAILABLE(macos(10.12), ios(14.0), tvos(16.0)) = 5
};
enum __attribute__((enum_extensibility(open))) MTLSamplerBorderColor : NSUInteger;
typedef enum MTLSamplerBorderColor MTLSamplerBorderColor;

enum API_AVAILABLE(macos(10.12), ios(14.0), tvos(16.0)) MTLSamplerBorderColor : NSUInteger {
    MTLSamplerBorderColorTransparentBlack = 0,
    MTLSamplerBorderColorOpaqueBlack = 1,
    MTLSamplerBorderColorOpaqueWhite = 2
};
enum __attribute__((enum_extensibility(open))) MTLSamplerReductionMode : NSUInteger;
typedef enum MTLSamplerReductionMode MTLSamplerReductionMode;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLSamplerReductionMode : NSUInteger {
    MTLSamplerReductionModeWeightedAverage = 0,
    MTLSamplerReductionModeMinimum = 1,
    MTLSamplerReductionModeMaximum = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLSamplerDescriptor : NSObject <NSCopying>
@property (nonatomic) MTLSamplerMinMagFilter minFilter;
@property (nonatomic) MTLSamplerMinMagFilter magFilter;
@property (nonatomic) MTLSamplerMipFilter mipFilter;
@property (nonatomic) NSUInteger maxAnisotropy;
@property (nonatomic) MTLSamplerAddressMode sAddressMode;
@property (nonatomic) MTLSamplerAddressMode tAddressMode;
@property (nonatomic) MTLSamplerAddressMode rAddressMode;
@property (nonatomic) MTLSamplerBorderColor borderColor API_AVAILABLE(ios(14.0), macos(10.12), tvos(16.0));
@property (nonatomic) MTLSamplerReductionMode reductionMode API_AVAILABLE(ios(26.0), macos(26.0));
@property (nonatomic) BOOL normalizedCoordinates;
@property (nonatomic) float lodMinClamp;
@property (nonatomic) float lodMaxClamp;
@property (nonatomic) BOOL lodAverage API_AVAILABLE(ios(9.0), macCatalyst(14.0), macos(11.0));
@property (nonatomic) float lodBias API_AVAILABLE(ios(26.0), macos(26.0));
@property (nonatomic) MTLCompareFunction compareFunction API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL supportArgumentBuffers API_AVAILABLE(ios(11.0), macos(10.13));
@property (copy, nonatomic, nullable) NSString *label;
@end

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLSamplerState <NSObject>
@property (readonly, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
