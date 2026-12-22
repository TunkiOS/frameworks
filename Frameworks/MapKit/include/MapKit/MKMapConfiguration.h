#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKMapElevationStyle : NSInteger;
typedef enum MKMapElevationStyle MKMapElevationStyle API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0), watchos(9.0));

enum MKMapElevationStyle : NSInteger {
    MKMapElevationStyleFlat = 0,
    MKMapElevationStyleRealistic
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface MKMapConfiguration : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (nonatomic) MKMapElevationStyle elevationStyle;
@end

#ifdef __cplusplus
}
#endif
