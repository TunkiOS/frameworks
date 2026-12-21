#import <AppKit/NSNibConnector.h>

NS_ASSUME_NONNULL_BEGIN

/// A connection that sets an outlet of the source to the destination.
@interface NSNibOutletConnector : NSNibConnector
/// Sets the source's outlet named by the label to the destination.
- (void)establishConnection;
@end

NS_ASSUME_NONNULL_END
