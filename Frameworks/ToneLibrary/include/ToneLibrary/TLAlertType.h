// Written for this project: Apple publishes no header for these. The numbers and names are those that Apple's
// NSStringFromTLAlertType and NSStringFromTLAlertPlaybackCompletionType give on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What an alert is for.
typedef NS_ENUM(NSInteger, TLAlertType) {
    /// Nothing.
    TLAlertTypeNone,
    /// Somebody calls.
    TLAlertTypeIncomingCall,
    /// A text message came.
    TLAlertTypeTextMessage,
    /// A text message came in the conversation that is open.
    TLAlertTypeTextMessageInConversation,
    /// Somebody left a voicemail.
    TLAlertTypeNewVoicemail,
    /// Mail came.
    TLAlertTypeNewMail,
    /// Mail was sent.
    TLAlertTypeSentMail,
    /// A tweet was sent.
    TLAlertTypeSentTweet,
    /// Something was posted to Facebook.
    TLAlertTypeFacebookPost,
    /// The photo library has news.
    TLAlertTypePhotosNotification,
    /// An event is near.
    TLAlertTypeCalendarAlert,
    /// A reminder is due.
    TLAlertTypeReminderAlert,
    /// Somebody wants to send something with AirDrop.
    TLAlertTypeAirDropInvitation,
    /// An alarm goes off.
    TLAlertTypeAlarm,
    /// A timer is over.
    TLAlertTypeTimer,
    /// A sketch or a tap came.
    TLAlertTypeDigitalTouch,
    /// The system has news.
    TLAlertTypeSystemNotification,
    /// An app has news.
    TLAlertTypeAppNotification,
    /// The authorities warn.
    TLAlertTypeEmergency,
    /// About the day's exercise.
    TLAlertTypeActivity,
    /// About a pass.
    TLAlertTypePassbook,
    /// It's time to breathe.
    TLAlertTypeBreathe,
    /// An emergency call.
    TLAlertTypeSOS,
    /// Another device wants text.
    TLAlertTypeContinuityKeyboard,
    /// A walkie-talkie call.
    TLAlertTypeWalkieTalkie,
    /// About the person's health.
    TLAlertTypeHealth,
    /// About sleep.
    TLAlertTypeSleep,
    /// About washing hands.
    TLAlertTypeHandwashing,
    /// From a classroom.
    TLAlertTypeClassroom,
    /// A sound was recognized.
    TLAlertTypeSoundRecognition,
};

/// How the playing of an alert ended.
typedef NS_ENUM(NSInteger, TLAlertPlaybackCompletionType) {
    /// It came to its end.
    TLAlertPlaybackCompletionTypePlayedToEnd,
    /// It was as long as it may be.
    TLAlertPlaybackCompletionTypeReachedMaximumDuration,
    /// The program stopped it.
    TLAlertPlaybackCompletionTypeStopped,
    /// The person stopped it.
    TLAlertPlaybackCompletionTypeUserInterruption,
    /// The system stopped it.
    TLAlertPlaybackCompletionTypeSystemInterruption,
    /// It couldn't be played.
    TLAlertPlaybackCompletionTypeFailed,
};

/// The name of a type, or four question marks.
FOUNDATION_EXPORT NSString *NSStringFromTLAlertType(TLAlertType type);
/// The name of an ending, or four question marks.
FOUNDATION_EXPORT NSString *NSStringFromTLAlertPlaybackCompletionType(TLAlertPlaybackCompletionType type);

NS_ASSUME_NONNULL_END
