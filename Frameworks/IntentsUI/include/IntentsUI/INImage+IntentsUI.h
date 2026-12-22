#pragma once
#include <os/availability.h>
#import <Intents/INImage.h>
#import <AppKit/AppKit.h>

@interface INImage(IntentsUI)
+ (nonnull instancetype)imageWithNSImage:(nonnull NSImage *)image API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos);
@end
