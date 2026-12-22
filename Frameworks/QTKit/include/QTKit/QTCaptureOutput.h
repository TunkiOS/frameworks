#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// Where a session's media goes. Its subclasses are the ones to use.
@interface QTCaptureOutput : NSObject
/// Its connections. There are none until it is in a session with inputs.
- (NSArray *)connections;
@end

NS_ASSUME_NONNULL_END
