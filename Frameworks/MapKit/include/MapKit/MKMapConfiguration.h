#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKMapElevationStyle : NSInteger;
typedef enum MKMapElevationStyle MKMapElevationStyle API_AVAILABLE(ios(16.0), tvos(16.0), macos(13.0), watchos(9.0));

/// Whether there are hills.
enum MKMapElevationStyle : NSInteger {
    /// The map is flat.
    MKMapElevationStyleFlat = 0,
    /// The map has hills.
    MKMapElevationStyleRealistic
};

/// What a map looks like. The subclasses are the kinds.
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface MKMapConfiguration : NSObject <NSSecureCoding, NSCopying>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Whether there are hills.
@property (nonatomic) MKMapElevationStyle elevationStyle;
@end

#ifdef __cplusplus
}
#endif
