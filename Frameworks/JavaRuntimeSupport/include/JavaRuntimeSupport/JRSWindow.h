#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

@interface NSWindow(JavaRuntimeSupport)
- (void)javaAddToOrderingGroup:(NSWindow *)ownedWindow API_UNAVAILABLE(ios);
- (void)javaRemoveFromOrderingGroup:(NSWindow *)ownedWindow API_UNAVAILABLE(ios);
@end
