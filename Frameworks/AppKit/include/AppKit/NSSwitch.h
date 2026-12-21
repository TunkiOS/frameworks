#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>

NS_ASSUME_NONNULL_BEGIN

/// A switch that is on or off. It has no cell: its value is its own, and a
/// click turns it over and sends the action.
API_AVAILABLE(macos(10.15)) NS_SWIFT_UI_ACTOR
@interface NSSwitch : NSControl

/// On or off. A mixed state reads back as mixed; any other nonzero number reads as on.
@property NSControlStateValue state;

@end

NS_ASSUME_NONNULL_END
