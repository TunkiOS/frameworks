#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSPasteboard.h>

@protocol NSSoundDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A sound read from a file or data, played through the system's audio
/// player. Sounds can be registered by name; the system's sounds are found
/// by name too.
@interface NSSound : NSObject <NSCopying, NSSecureCoding, NSPasteboardReading, NSPasteboardWriting>

/// A sound from a file.
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url byReference:(BOOL)byRef;
/// A sound from a file by path.
- (nullable instancetype)initWithContentsOfFile:(NSString *)path byReference:(BOOL)byRef;
/// A sound from audio data.
- (nullable instancetype)initWithData:(NSData *)data;
/// Registers the sound under a name, or unregisters it with nil; NO when the name is taken.
- (BOOL)setName:(nullable NSSoundName)string;
/// The name the sound is registered under.
@property (nullable, readonly, copy) NSSoundName name;
/// Whether the pasteboard holds a sound.
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard;
/// The audio types a sound can be read from.
@property (class, readonly, copy) NSArray<NSString *> *soundUnfilteredTypes;
/// The sound on a pasteboard.
- (nullable instancetype)initWithPasteboard:(NSPasteboard *)pasteboard;
/// Puts the sound on a pasteboard.
- (void)writeToPasteboard:(NSPasteboard *)pasteboard;
/// Starts playing; NO when it is already playing.
- (BOOL)play;
/// Pauses; NO when it is not playing.
- (BOOL)pause;
/// Goes on after a pause; NO when it is not paused.
- (BOOL)resume;
/// Stops and goes back to the start.
- (BOOL)stop;
/// Whether the sound is playing; a paused sound still is.
@property (getter=isPlaying, readonly) BOOL playing;
/// Told when the sound finishes.
@property (nullable, weak) id<NSSoundDelegate> delegate;
/// How long the sound lasts, in seconds.
@property (readonly) NSTimeInterval duration;
/// How loud the sound plays, from 0 to 1.
@property float volume;
/// Where in the sound playing is, in seconds.
@property NSTimeInterval currentTime;
/// Whether the sound starts again when it ends.
@property BOOL loops;
/// The output device, nil for the default.
@property (nullable, copy) NSSoundPlaybackDeviceIdentifier playbackDeviceIdentifier;

@end

/// The older settings and type lists of sounds.
@interface NSSound (NSDeprecated)
/// Kept as set, nil until then; it does not change which speaker plays which channel.
- (void)setChannelMapping:(null_unspecified NSArray *)channelMapping API_DEPRECATED("", macos(10.5, 10.9)) API_UNAVAILABLE(macCatalyst);
/// The mapping set, nil until then.
- (null_unspecified NSArray *)channelMapping API_DEPRECATED("", macos(10.5, 10.9)) API_UNAVAILABLE(macCatalyst);
/// The extensions and file type codes of the sound files that are read.
+ (null_unspecified NSArray *)soundUnfilteredFileTypes API_DEPRECATED("", macos(10.0, 10.5)) API_UNAVAILABLE(macCatalyst);
/// The older pasteboard type a sound is read from.
+ (null_unspecified NSArray *)soundUnfilteredPasteboardTypes API_DEPRECATED("", macos(10.0, 10.5)) API_UNAVAILABLE(macCatalyst);
@end

/// The way to find a sound by name.
@interface NSSound (NSSoundFactory)
/// The sound registered under a name, else one of the system's or the
/// application's sound files of that name.
+ (nullable NSSound *)soundNamed:(NSSoundName)name;
@end

@interface NSBundle (NSBundleSoundExtensions)
/// The path of the bundle's sound resource of a name, with any audio extension.
- (nullable NSString *)pathForSoundResource:(NSSoundName)name;
@end

NS_ASSUME_NONNULL_END
