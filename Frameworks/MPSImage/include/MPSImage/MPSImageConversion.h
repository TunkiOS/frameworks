#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>
#import <CoreGraphics/CGColorConversionInfo.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSImageConversion : MPSUnaryImageKernel
@property (readonly, nonatomic) MPSAlphaType sourceAlpha;
@property (readonly, nonatomic) MPSAlphaType destinationAlpha;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device srcAlpha:(MPSAlphaType)srcAlpha destAlpha:(MPSAlphaType)destAlpha backgroundColor:(nullable CGFloat *)backgroundColor conversionInfo:(nullable CGColorConversionInfoRef)conversionInfo;
@end

#ifdef __cplusplus
}
#endif
