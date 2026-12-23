// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What a sound is made of.
typedef NS_ENUM(NSUInteger, MTSoundType) {
    /// A tone of ToneLibrary.
    MTSoundTypeTone = 2,
    /// A song of the media library.
    MTSoundTypeSong = 3,
};

/// What a sound is for.
typedef NS_ENUM(NSUInteger, MTSoundCategory) {
    /// An alarm.
    MTSoundCategoryAlarm,
    /// A timer.
    MTSoundCategoryTimer,
    /// The reminder to go to bed.
    MTSoundCategoryGoToSleep,
    /// The alarm that ends the night.
    MTSoundCategoryWakeUp,
};

/// What an alarm or a timer sounds like. It never changes.
@interface MTSound : NSObject <NSCopying>

/// A tone, by its identifier in ToneLibrary. Without one, it is what is usual.
+ (instancetype)toneSoundWithIdentifier:(nullable NSString *)identifier
                    vibrationIdentifer:(nullable NSString *)vibrationIdentifier
                                volume:(nullable NSNumber *)volume NS_SWIFT_NAME(toneSound(withIdentifier:vibrationIdentifer:volume:));
/// A song, by its number in the media library.
+ (instancetype)songSoundWithIdentifier:(nullable NSNumber *)identifier
                   vibrationIdentifier:(nullable NSString *)vibrationIdentifier
                                volume:(nullable NSNumber *)volume NS_SWIFT_NAME(songSound(withIdentifier:vibrationIdentifier:volume:));

/// The sound that new alarms or timers get.
+ (MTSound *)defaultSoundForCategory:(MTSoundCategory)category;
/// Changes that sound. Nil brings back the usual one.
+ (void)setDefaultSound:(nullable MTSound *)sound forCategory:(MTSoundCategory)category;
/// The name of a category.
+ (NSString *)descriptionForCategory:(MTSoundCategory)category;

/// What it is made of.
@property (nonatomic, readonly) MTSoundType soundType;
/// The identifier of the tone.
@property (nonatomic, readonly, nullable) NSString *toneIdentifier;
/// The number of the song.
@property (nonatomic, readonly, nullable) NSNumber *mediaItemIdentifier;
/// The identifier of the vibration.
@property (nonatomic, readonly, nullable) NSString *vibrationIdentifier;
/// How loud it is, from 0 to 1. Without it, as loud as the device.
@property (nonatomic, readonly, nullable) NSNumber *soundVolume;

/// Whether it is the tone that makes no sound.
- (BOOL)isSilent;
/// The same with another volume.
- (MTSound *)soundByUpdatingVolume:(nullable NSNumber *)volume;
/// The same with another vibration.
- (MTSound *)soundByUpdatingVibrationIdentifier:(nullable NSString *)vibrationIdentifier;
/// Whether another is the same.
- (BOOL)isEqualToSound:(nullable MTSound *)sound;

@end

NS_ASSUME_NONNULL_END
