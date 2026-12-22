#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <CoreAudioKit/AUCustomViewPersistentData.h>
#import <AudioUnit/AudioUnit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AUGenericViewDisplayFlags : UInt32;
typedef enum AUGenericViewDisplayFlags AUGenericViewDisplayFlags;

enum AUGenericViewDisplayFlags : UInt32 {
    AUViewTitleDisplayFlag = 1 << 0,
    AUViewPropertiesDisplayFlag = 1 << 1,
    AUViewParametersDisplayFlag = 1 << 2
};

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos)
@interface AUGenericView : NSView <AUCustomViewPersistentData> {
@private
    void *_reserved[32];
}
@property (readonly) AudioUnit _Nonnull audioUnit;
@property BOOL showsExpertParameters;
- (nonnull AUGenericView *)initWithAudioUnit:(nonnull AudioUnit)au;
- (nonnull AUGenericView *)initWithAudioUnit:(nonnull AudioUnit)inAudioUnit displayFlags:(AUGenericViewDisplayFlags)inFlags;
@end

#ifdef __cplusplus
}
#endif
