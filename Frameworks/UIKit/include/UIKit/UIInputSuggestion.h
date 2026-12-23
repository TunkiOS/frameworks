#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A suggestion a text input may show above the keyboard. The base class holds nothing.
API_UNAVAILABLE(tvos, watchos, visionos)
@interface UIInputSuggestion : NSObject
@end

/// A suggested reply to a conversation.
API_UNAVAILABLE(tvos, watchos, visionos)
@interface UISmartReplySuggestion : UIInputSuggestion
/// The reply's text; nil for a suggestion made outside the system.
@property (copy, nonatomic, readonly, null_unspecified) NSString *smartReply;
@end

NS_ASSUME_NONNULL_END
