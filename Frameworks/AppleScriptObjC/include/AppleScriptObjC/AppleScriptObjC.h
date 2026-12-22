#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface NSBundle(AppleScriptObjectiveC)
- (void)loadAppleScriptObjectiveCScripts API_AVAILABLE(macos(10.6));
@end
