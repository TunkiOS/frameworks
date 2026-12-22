#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLImageSizeConstraint.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLImageConstraint : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSInteger pixelsHigh;
@property (readonly, nonatomic) NSInteger pixelsWide;
@property (readonly, nonatomic) OSType pixelFormatType;
@property (readonly, nonatomic) MLImageSizeConstraint * _Nonnull sizeConstraint API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
- (nonnull instancetype)init __attribute__((unavailable)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif
