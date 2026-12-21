#import <AppKit/NSNibConnector.h>

NS_ASSUME_NONNULL_BEGIN

/// A connection that has the source send an action to the destination.
@interface NSNibControlConnector : NSNibConnector
/// Makes the destination the source's target and the label its action.
- (void)establishConnection;
@end

NS_ASSUME_NONNULL_END
