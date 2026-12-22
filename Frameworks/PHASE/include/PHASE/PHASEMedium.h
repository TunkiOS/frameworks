#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PHASEMediumPreset : NSInteger;
typedef enum PHASEMediumPreset PHASEMediumPreset;

enum __attribute__((swift_name("PHASEMedium.Preset"))) PHASEMediumPreset : NSInteger {
    PHASEMediumPresetAir = 'mdAr'
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMedium : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine preset:(PHASEMediumPreset)preset;
@end

#ifdef __cplusplus
}
#endif
