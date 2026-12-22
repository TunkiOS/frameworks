#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// What brings media into a session. `QTCaptureDeviceInput` is the one to use.
@interface QTCaptureInput : NSObject
/// A connection for each stream of media it brings.
- (NSArray *)connections;
@end

NS_ASSUME_NONNULL_END
