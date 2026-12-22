#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PHASEMaterialPreset : NSInteger;
typedef enum PHASEMaterialPreset PHASEMaterialPreset;

enum PHASEMaterialPreset : NSInteger {
    PHASEMaterialPresetCardboard = 'mCrd',
    PHASEMaterialPresetGlass = 'mGls',
    PHASEMaterialPresetBrick = 'mBrk',
    PHASEMaterialPresetConcrete = 'mCcr',
    PHASEMaterialPresetDrywall = 'mDrw',
    PHASEMaterialPresetWood = 'mWud'
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEMaterial : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine preset:(PHASEMaterialPreset)preset;
@end

#ifdef __cplusplus
}
#endif
