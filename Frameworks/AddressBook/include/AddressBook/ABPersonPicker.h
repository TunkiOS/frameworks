#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@protocol ABPersonPickerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(macCatalyst)
@interface ABPersonPicker : NSObject
@property (copy) NSArray *properties;
@property (assign) id<ABPersonPickerDelegate> delegate;
- (void)showRelativeToRect:(NSRect)positioningRect ofView:(NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge;
- (void)close;
@end

#ifdef __cplusplus
}
#endif
