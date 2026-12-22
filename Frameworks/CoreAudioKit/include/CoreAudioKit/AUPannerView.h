#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <AudioUnit/AudioUnit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos)
@interface AUPannerView : NSView
@property (readonly) AudioUnit _Nonnull audioUnit;
+ (nonnull AUPannerView *)AUPannerViewWithAudioUnit:(nonnull AudioUnit)au;
@end

#ifdef __cplusplus
}
#endif
