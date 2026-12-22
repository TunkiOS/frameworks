#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

@interface NSEvent(JavaRuntimeSupport)
- (unichar)deadKeyCharacter API_UNAVAILABLE(ios);
- (BOOL)willBeHandledByComplexInputMethod API_UNAVAILABLE(ios);
@end
