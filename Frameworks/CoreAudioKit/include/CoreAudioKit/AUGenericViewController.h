#pragma once
#include <os/availability.h>
#import <CoreAudioKit/AUViewController.h>
#import <AVFoundation/AVFoundation.h>

typedef NSColor AUViewColor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0))
@interface AUGenericViewController : NSViewController
@property (nonatomic, strong, nullable) AUAudioUnit *auAudioUnit;
@end

#ifdef __cplusplus
}
#endif
