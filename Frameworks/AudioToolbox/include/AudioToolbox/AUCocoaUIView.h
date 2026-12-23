#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <AudioToolbox/AUComponent.h>

@class NSView;

@protocol AUCocoaUIBase
- (unsigned int)interfaceVersion;
- (NSView * _Nullable)uiViewForAudioUnit:(nonnull AudioUnit)inAudioUnit withSize:(NSSize)inPreferredSize;
@end

#endif
#endif
