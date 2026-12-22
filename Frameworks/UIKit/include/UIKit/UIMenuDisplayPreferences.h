#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// How a menu would like its elements laid out.
API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIMenuDisplayPreferences : NSObject <NSCopying, NSSecureCoding>

/// The most lines an element's title wraps to; NSIntegerMax, no limit, at first.
@property (nonatomic, assign) NSInteger maximumNumberOfTitleLines;

@end

NS_ASSUME_NONNULL_END
