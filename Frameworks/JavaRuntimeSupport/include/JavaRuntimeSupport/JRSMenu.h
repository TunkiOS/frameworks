#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(ios) extern NSString *const JRSMenuDidReuseItemNotification API_DEPRECATED("No longer supported.", macos(10.10, 11.0));

__attribute__((visibility("default"))) API_UNAVAILABLE(ios)
@protocol JRSMenuDelegate <NSObject>
@optional
- (void)handleJavaMouseEvent:(NSEvent *)event API_UNAVAILABLE(ios);
- (void)handleJavaMenuItemTargetedAtIndex:(NSUInteger)menuIndex rect:(NSRect)rect API_UNAVAILABLE(ios);
@end

@interface NSMenu(JavaRuntimeSupport)
+ (NSMenu *)javaMenuWithTitle:(NSString *)title API_UNAVAILABLE(ios);
- (void)setJavaMenuDelegate:(id<JRSMenuDelegate>)delegate API_UNAVAILABLE(ios);
- (BOOL)isJavaMenu API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
