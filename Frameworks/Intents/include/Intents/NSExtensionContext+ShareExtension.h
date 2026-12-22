#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INIntent;

@interface NSExtensionContext(ShareExtension)
@property (readonly, atomic, strong, nullable) INIntent *intent API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos);
@end
