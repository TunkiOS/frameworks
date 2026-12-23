// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>
#import <ToneLibrary/TLAlertConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

/// A tone that can be played.
@interface TLAlert : NSObject

/// An alert that sounds as a configuration says. Nil if that is silent.
+ (nullable instancetype)alertWithConfiguration:(TLAlertConfiguration *)configuration NS_SWIFT_NAME(alert(with:));
/// An alert with the tone of a type. Nil if that is silent.
- (nullable instancetype)initWithType:(TLAlertType)type;

/// What it sounds like.
@property (nonatomic, readonly) TLAlertConfiguration *configuration;
/// What it is for.
@property (nonatomic, readonly) TLAlertType type;
/// The tone it plays. Nil if it only plays a file.
@property (nonatomic, readonly, nullable) NSString *toneIdentifier;

/// Plays it.
- (void)play;
/// Plays it, and says on some queue how that ended.
- (void)playWithCompletionHandler:(void (^_Nullable)(TLAlertPlaybackCompletionType type, NSError *_Nullable error))completionHandler;
/// Stops it.
- (void)stop;

@end

/// The domain of the errors of alerts.
FOUNDATION_EXPORT NSErrorDomain const TLAlertErrorDomain;

NS_ASSUME_NONNULL_END
