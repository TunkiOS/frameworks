#import <MediaPlayer/MediaPlayer.h>

// What the classes share: the functions of Bridge.swift, and how remote commands are sent.

#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

#if TARGET_OS_OSX
typedef NSImage MPPicture;
#else
typedef UIImage MPPicture;
#endif

/// The commands that a media key can mean, with the numbers of the private module's.
typedef NS_ENUM(NSInteger, MPKeyCommand) {
    MPKeyCommandToggle, MPKeyCommandPlay, MPKeyCommandPause, MPKeyCommandStop, MPKeyCommandNext, MPKeyCommandPrevious
};

/// The size to ask an artwork for.
extern HIDDEN CGSize MPArtworkSize(CGSize wanted, CGSize bounds);
/// Shows what is playing in the system's media controls, or nothing.
extern HIDDEN void MPShowPlaying(NSDictionary<NSString *, id> *info, NSInteger state);
/// Lets the platform report media keys: `keys` gives the commands that have a target, one bit each, and `press` sends one.
/// Both are called on the main queue.
extern HIDDEN void MPListenForKeys(NSUInteger (^keys)(void), void (^press)(MPKeyCommand command));

@interface MPRemoteCommand ()
- (instancetype)initPrivately;
/// Whether it is enabled and has a target.
- (BOOL)isHeard;
/// Calls its targets with an event, and returns whether one of them could do what is asked.
- (BOOL)send:(MPRemoteCommandEvent *)event;
@end
@interface MPRemoteCommandCenter ()
/// Begins to hear media keys.
+ (void)listen;
@end
@interface MPRemoteCommandEvent ()
- (instancetype)initWithCommand:(MPRemoteCommand *)command;
@end
