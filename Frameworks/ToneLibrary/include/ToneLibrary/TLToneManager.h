// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>
#import <ToneLibrary/TLAlertType.h>

NS_ASSUME_NONNULL_BEGIN

/// The tones on this machine.
///
/// A tone is known by an identifier: "system:" with the name of a ringtone, "texttone:" with the name of a shorter alert, "<default>"
/// for the usual ringtone, or "<none>".
@interface TLToneManager : NSObject

/// The one that the whole program uses.
+ (instancetype)sharedToneManager;

/// The usual ringtone.
@property (nonatomic, readonly) NSString *defaultRingtoneIdentifier;
/// The usual tone of a type. Nil if there is no such type.
- (nullable NSString *)defaultToneIdentifierForAlertType:(TLAlertType)type;
/// The tone of a type.
- (nullable NSString *)currentToneIdentifierForAlertType:(TLAlertType)type;

/// Whether there is such a tone.
- (BOOL)toneWithIdentifierIsValid:(nullable NSString *)identifier;
/// The name a person knows a tone by.
- (nullable NSString *)nameForToneIdentifier:(nullable NSString *)identifier;
/// Where a tone's sound is.
- (nullable NSString *)filePathForToneIdentifier:(nullable NSString *)identifier;

@end

/// The identifier for silence.
FOUNDATION_EXPORT NSString *const TLToneIdentifierNone;

NS_ASSUME_NONNULL_END
