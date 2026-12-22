#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

@interface NSCursor(JavaRuntimeSupport)
+ (NSCursor *)javaBusyButClickableCursor API_UNAVAILABLE(ios);
+ (NSCursor *)javaResizeNECursor API_UNAVAILABLE(ios);
+ (NSCursor *)javaResizeNWCursor API_UNAVAILABLE(ios);
+ (NSCursor *)javaResizeSECursor API_UNAVAILABLE(ios);
+ (NSCursor *)javaResizeSWCursor API_UNAVAILABLE(ios);
+ (NSCursor *)javaMoveCursor API_UNAVAILABLE(ios);
+ (void)javaSetAllowsCursorSetInBackground:(BOOL)allows API_UNAVAILABLE(ios);
@end
