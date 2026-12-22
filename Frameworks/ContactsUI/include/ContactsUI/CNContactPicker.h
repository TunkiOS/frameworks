#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@protocol CNContactPickerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11))
@interface CNContactPicker : NSObject
@property (copy) NSArray<NSString *> * _Nonnull displayedKeys;
@property (weak) id<CNContactPickerDelegate> _Nullable delegate;
- (void)showRelativeToRect:(NSRect)positioningRect ofView:(nonnull NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge;
- (void)close;
@end

#ifdef __cplusplus
}
#endif
