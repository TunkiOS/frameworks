#pragma once
#include <os/availability.h>
#import <Intents/INMediaSearch.h>

@interface INMediaSearch(Deprecated)
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *activityNames API_DEPRECATED("No longer supported.", ios(13.0, 13.0), watchos(6.0, 6.0));
@end
