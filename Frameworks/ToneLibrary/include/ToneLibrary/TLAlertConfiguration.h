// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>
#import <ToneLibrary/TLAlertType.h>

NS_ASSUME_NONNULL_BEGIN

/// What an alert sounds like.
///
/// Once an alert was made of it, it can't be changed any more: that raises an exception. A copy can be.
@interface TLAlertConfiguration : NSObject <NSCopying>

/// A configuration with the usual values of a type.
- (instancetype)initWithType:(TLAlertType)type;

/// What the alert is for.
@property (nonatomic, readonly) TLAlertType type;
/// What it is about in more detail.
@property (nonatomic, copy, nullable) NSString *topic;
/// The tone. Without one, or with one that doesn't exist, it is the type's.
@property (nonatomic, copy, nullable) NSString *toneIdentifier;
/// A sound file to play in place of the tone.
@property (nonatomic, copy, nullable) NSURL *externalToneFileURL;
/// How loud it is, from 0 to 1.
@property (nonatomic) float audioVolume;
/// Whether a program ever set how loud it is.
@property (nonatomic, readonly) BOOL _hasCustomAudioVolume;
/// Whether the person only wants to hear what the tone is like.
@property (nonatomic, getter=isForPreview) BOOL forPreview;
/// After how many seconds it ends in any case. 0 is for no such limit.
@property (nonatomic) NSTimeInterval maximumDuration;
/// Whether it starts again at its end. Calls, alarms, timers and classrooms do so at first.
@property (nonatomic) BOOL shouldRepeat;
/// Whether it is heard although the device is silenced.
@property (nonatomic) BOOL shouldIgnoreRingerSwitch;

@end

NS_ASSUME_NONNULL_END
