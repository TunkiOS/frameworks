#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTimeRange.h>

@class QTDataReference, QTTrack;

NS_ASSUME_NONNULL_BEGIN

/// The pasteboard type of a movie's data.
QTKIT_EXTERN NSString * const QTMoviePasteboardType;
/// Posted when a movie becomes editable, or stops being.
QTKIT_EXTERN NSString * const QTMovieEditabilityDidChangeNotification;
/// Posted after what is in a movie was changed.
QTKIT_EXTERN NSString * const QTMovieEditedNotification;
/// Posted when more of a movie is there, or it couldn't be read.
QTKIT_EXTERN NSString * const QTMovieLoadStateDidChangeNotification;
/// Posted when a movie starts or stops looping, or loops another way.
QTKIT_EXTERN NSString * const QTMovieLoopModeDidChangeNotification;
/// Posted for a message of a movie's to its program.
QTKIT_EXTERN NSString * const QTMovieMessageStringPostedNotification;
/// Posted when a movie starts, stops or changes its rate, with the new rate.
QTKIT_EXTERN NSString * const QTMovieRateDidChangeNotification;
/// Posted when a movie's selection changes.
QTKIT_EXTERN NSString * const QTMovieSelectionDidChangeNotification;
/// Posted when a movie's natural size changes.
QTKIT_EXTERN NSString * const QTMovieNaturalSizeDidChangeNotification;
/// Posted when the size a movie is shown at changes.
QTKIT_EXTERN NSString * const QTMovieSizeDidChangeNotification;
/// Posted for a movie's report of how it is doing.
QTKIT_EXTERN NSString * const QTMovieStatusStringPostedNotification;
/// Posted when a movie's time becomes another than playing would have made it.
QTKIT_EXTERN NSString * const QTMovieTimeDidChangeNotification;
/// Posted when a movie's volume changes, or it is muted or not.
QTKIT_EXTERN NSString * const QTMovieVolumeDidChangeNotification;
/// Posted when a movie has played to its end.
QTKIT_EXTERN NSString * const QTMovieDidEndNotification;
/// Posted when a movie gets to another chapter.
QTKIT_EXTERN NSString * const QTMovieChapterDidChangeNotification;
/// Posted when a movie's chapters change.
QTKIT_EXTERN NSString * const QTMovieChapterListDidChangeNotification;
/// Posted when a movie asks to fill the screen.
QTKIT_EXTERN NSString * const QTMovieEnterFullScreenRequestNotification;
/// Posted when a movie asks to leave the full screen.
QTKIT_EXTERN NSString * const QTMovieExitFullScreenRequestNotification;
/// Posted when a movie asks to have its window closed.
QTKIT_EXTERN NSString * const QTMovieCloseWindowRequestNotification;
/// Posted when a movie's aperture mode changes.
QTKIT_EXTERN NSString * const QTMovieApertureModeDidChangeNotification;
/// The text of a movie's message, a string.
QTKIT_EXTERN NSString * const QTMovieMessageNotificationParameter;
/// The new rate, a number.
QTKIT_EXTERN NSString * const QTMovieRateDidChangeNotificationParameter;
/// What kind of status is reported, a number.
QTKIT_EXTERN NSString * const QTMovieStatusFlagsNotificationParameter;
/// The status or error reported, a number.
QTKIT_EXTERN NSString * const QTMovieStatusCodeNotificationParameter;
/// The text of the status, a string.
QTKIT_EXTERN NSString * const QTMovieStatusStringNotificationParameter;
/// The ID of the movie the delegate is asked for, a number.
QTKIT_EXTERN NSString * const QTMovieTargetIDNotificationParameter;
/// The name of the movie the delegate is asked for, a string.
QTKIT_EXTERN NSString * const QTMovieTargetNameNotificationParameter;
/// Whether to write another type of file, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieExport;
/// The type of file to write, a number with a four-character code.
QTKIT_EXTERN NSString * const QTMovieExportType;
/// Whether to put all the media in the file, a Boolean number. It always is.
QTKIT_EXTERN NSString * const QTMovieFlatten;
/// Settings for a QuickTime export component, data. They are ignored.
QTKIT_EXTERN NSString * const QTMovieExportSettings;
/// Whose QuickTime export component to use, a number. It is ignored.
QTKIT_EXTERN NSString * const QTMovieExportManufacturer;
/// The codec for an added image, a string of four characters.
QTKIT_EXTERN NSString * const QTAddImageCodecType;
/// The quality of an added image, a number from 0 to 1024.
QTKIT_EXTERN NSString * const QTAddImageCodecQuality;
/// Where the movie is, a `QTDataReference`.
QTKIT_EXTERN NSString * const QTMovieDataReferenceAttribute;
/// The pasteboard to open a movie from, an `NSPasteboard`.
QTKIT_EXTERN NSString * const QTMoviePasteboardAttribute;
/// The bytes to open a movie from, data.
QTKIT_EXTERN NSString * const QTMovieDataAttribute;
/// Where in its file a movie starts, a number of bytes.
QTKIT_EXTERN NSString * const QTMovieFileOffsetAttribute;
/// Whether opening may ask the user nothing, a Boolean number. It never does.
QTKIT_EXTERN NSString * const QTMovieDontInteractWithUserAttribute;
/// Whether to look for the other files a movie refers to, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieResolveDataRefsAttribute;
/// Whether to ask the user for files that aren't found, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieAskUnresolvedDataRefsAttribute;
/// Whether opening may go on after the initializer returns, a Boolean number, true by default.
QTKIT_EXTERN NSString * const QTMovieOpenAsyncOKAttribute;
/// Whether opening must go on after the initializer returns, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieOpenAsyncRequiredAttribute;
/// Whether the movie is only to be played, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieOpenForPlaybackAttribute;
/// How the shape of the pixels and the clean aperture are treated: one of the `QTMovieApertureMode` constants.
QTKIT_EXTERN NSString * const QTMovieApertureModeAttribute;
/// The part that plays, a time range in a value.
QTKIT_EXTERN NSString * const QTMovieActiveSegmentAttribute;
/// Whether one track of each group of alternates is chosen by language and quality, as at first, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieAutoAlternatesAttribute;
/// The movie's copyright, a string.
QTKIT_EXTERN NSString * const QTMovieCopyrightAttribute;
/// When the movie was made, a date.
QTKIT_EXTERN NSString * const QTMovieCreationTimeAttribute;
/// The size the movie is shown at, a size in a value.
QTKIT_EXTERN NSString * const QTMovieCurrentSizeAttribute;
/// Where playback is, a time in a value.
QTKIT_EXTERN NSString * const QTMovieCurrentTimeAttribute;
/// How many bytes the movie's data has, a number.
QTKIT_EXTERN NSString * const QTMovieDataSizeAttribute;
/// The movie's delegate, which isn't retained.
QTKIT_EXTERN NSString * const QTMovieDelegateAttribute;
/// The movie's title, or without one its file's name, a string.
QTKIT_EXTERN NSString * const QTMovieDisplayNameAttribute;
/// How long the movie is, a time in a value.
QTKIT_EXTERN NSString * const QTMovieDurationAttribute;
/// Whether the movie can be edited, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieEditableAttribute;
/// The path of the movie's file, a string.
QTKIT_EXTERN NSString * const QTMovieFileNameAttribute;
/// Whether any track has a size for each aperture mode, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieHasApertureModeDimensionsAttribute;
/// Whether the movie has sound, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieHasAudioAttribute;
/// Whether the movie lasts any time, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieHasDurationAttribute;
/// Whether the movie has video, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieHasVideoAttribute;
/// Whether the movie is active, as at first, a Boolean number. One that isn't doesn't play on, and isn't shown.
QTKIT_EXTERN NSString * const QTMovieIsActiveAttribute;
/// Whether the movie answers clicks and keys, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieIsInteractiveAttribute;
/// Whether the movie plays from a start to an end, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieIsLinearAttribute;
/// Whether the movie can go from picture to picture, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieIsSteppableAttribute;
/// How much of the movie is there, a number: one of the `QTMovieLoadState` constants.
QTKIT_EXTERN NSString * const QTMovieLoadStateAttribute;
/// Why the movie couldn't be read, an error.
QTKIT_EXTERN NSString * const QTMovieLoadStateErrorAttribute;
/// Whether the movie starts again at its end, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieLoopsAttribute;
/// Whether the movie plays back the other way at its ends, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieLoopsBackAndForthAttribute;
/// When the movie was last changed, a date.
QTKIT_EXTERN NSString * const QTMovieModificationTimeAttribute;
/// Whether the movie is muted, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieMutedAttribute;
/// The size of the movie's tracks together, a size in a value.
QTKIT_EXTERN NSString * const QTMovieNaturalSizeAttribute;
/// Whether every picture is shown, however long that takes, and no sound is played, a Boolean number.
QTKIT_EXTERN NSString * const QTMoviePlaysAllFramesAttribute;
/// Whether only the selection plays, a Boolean number.
QTKIT_EXTERN NSString * const QTMoviePlaysSelectionOnlyAttribute;
/// Where the movie's poster is, a time in a value.
QTKIT_EXTERN NSString * const QTMoviePosterTimeAttribute;
/// Whether the movie prefers to be muted, a Boolean number.
QTKIT_EXTERN NSString * const QTMoviePreferredMutedAttribute;
/// The rate the movie prefers, a number.
QTKIT_EXTERN NSString * const QTMoviePreferredRateAttribute;
/// The volume the movie prefers, a number.
QTKIT_EXTERN NSString * const QTMoviePreferredVolumeAttribute;
/// Whether only the preview plays, a Boolean number.
QTKIT_EXTERN NSString * const QTMoviePreviewModeAttribute;
/// The movie's preview, a time range in a value.
QTKIT_EXTERN NSString * const QTMoviePreviewRangeAttribute;
/// How fast the movie plays, a number.
QTKIT_EXTERN NSString * const QTMovieRateAttribute;
/// The movie's selection, a time range in a value.
QTKIT_EXTERN NSString * const QTMovieSelectionAttribute;
/// How many units of the movie's time make a second, a number. It can only be raised.
QTKIT_EXTERN NSString * const QTMovieTimeScaleAttribute;
/// The movie's address, a URL.
QTKIT_EXTERN NSString * const QTMovieURLAttribute;
/// How loud the movie is, a number from 0 to 1.
QTKIT_EXTERN NSString * const QTMovieVolumeAttribute;
/// Whether sound keeps its pitch at other rates, a Boolean number. At first it
/// doesn't, and goes up and down with the rate.
QTKIT_EXTERN NSString * const QTMovieRateChangesPreservePitchAttribute;
/// Tracks have the size they were given.
QTKIT_EXTERN NSString * const QTMovieApertureModeClassic;
/// Pixels have their right shape, and the edges past the clean aperture are cut.
QTKIT_EXTERN NSString * const QTMovieApertureModeClean;
/// Pixels have their right shape, and nothing is cut.
QTKIT_EXTERN NSString * const QTMovieApertureModeProduction;
/// Pixels are shown as they are coded.
QTKIT_EXTERN NSString * const QTMovieApertureModeEncodedPixels;
/// The size of the image, a size in a value. The movie's current size without it.
QTKIT_EXTERN NSString * const QTMovieFrameImageSize;
/// What kind of image to make: one of the `QTMovieFrameImageType` constants.
QTKIT_EXTERN NSString * const QTMovieFrameImageType;
/// An `NSImage`, which is made without a type.
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeNSImage;
/// A Core Graphics image.
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCGImageRef;
/// A Core Image image.
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCIImage;
/// A Core Video pixel buffer.
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCVPixelBufferRef;
/// A Core Video OpenGL texture, for which the context and its pixel format are needed.
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCVOpenGLTextureRef;
/// The CGL context for a texture, a pointer in a value.
QTKIT_EXTERN NSString * const QTMovieFrameImageOpenGLContext;
/// The CGL pixel format of that context, a pointer in a value.
QTKIT_EXTERN NSString * const QTMovieFrameImagePixelFormat;
/// The classes of the representations of an `NSImage`, an array.
QTKIT_EXTERN NSString * const QTMovieFrameImageRepresentationsType;
/// Whether to join the two fields of a picture, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieFrameImageDeinterlaceFields;
/// Whether to make the image as good as can be, a Boolean number. It always is.
QTKIT_EXTERN NSString * const QTMovieFrameImageHighQuality;
/// Whether to use one field of a picture only, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieFrameImageSingleField;
/// Whether more images will follow, a Boolean number.
QTKIT_EXTERN NSString * const QTMovieFrameImageSessionMode;
/// Raised when a movie that isn't editable is edited.
QTKIT_EXTERN NSString * const QTMovieUneditableException;
/// Raised when a movie opened for playback only is asked for something else.
QTKIT_EXTERN NSString * const QTDisallowedForInitializationPurposeException;
/// The name of a chapter, a string.
QTKIT_EXTERN NSString * const QTMovieChapterName;
/// When a chapter starts, a time in a value.
QTKIT_EXTERN NSString * const QTMovieChapterStartTime;
/// The track chapters are for, a `QTTrack`.
QTKIT_EXTERN NSString * const QTMovieChapterTargetTrackAttribute;

/// Which files are asked for.
typedef enum {
    /// Still images too, each a movie of one picture.
    QTIncludeStillImageTypes = 1,
    /// Files that QuickTime had to make a movie of first, too.
    QTIncludeTranslatableTypes = 2,
    /// Files that are seldom used as movies, such as text, too.
    QTIncludeAggressiveTypes = 4,
    /// Types known only at run time, too.
    QTIncludeDynamicTypes = 8,
    /// The types movies usually have.
    QTIncludeCommonTypes = 0,
    /// Every type.
    QTIncludeAllTypes = 65535,
} QTMovieFileTypeOptions;

/// How far an operation is.
typedef enum {
    /// It is about to start.
    QTMovieOperationBeginPhase = 0,
    /// It got further.
    QTMovieOperationUpdatePercentPhase = 1,
    /// It is over.
    QTMovieOperationEndPhase = 2,
} QTMovieOperationPhase;

/// How much of a movie is there: one of the `QTMovieLoadState` constants.
typedef NSInteger QTMovieLoadState;
enum {
    /// The movie couldn't be read.
    QTMovieLoadStateError = -1,
    /// What the movie is made of isn't known yet.
    QTMovieLoadStateLoading = 1000,
    /// The movie's tracks and attributes are there.
    QTMovieLoadStateLoaded = 2000,
    /// Enough is there to start playing.
    QTMovieLoadStatePlayable = 10000,
    /// Enough is there to play to the end without waiting.
    QTMovieLoadStatePlaythroughOK = 20000,
    /// All of the movie is there.
    QTMovieLoadStateComplete = 100000,
};

/// What a movie's delegate may implement.
@interface NSObject (QTMovie_Delegate)
/// Asked when a link of the movie's HREF track is clicked, or opens by itself: whether the delegate opened it.
- (BOOL)movie:(QTMovie *)movie linkToURL:(NSURL *)url;
/// Asked as a movie loads: whether to go on. Not documented, and never asked here.
- (BOOL)movieShouldLoadData:(nullable id)sender;
/// Asked before a movie plays on: true when the delegate did what there is to do.
- (BOOL)movieShouldTask:(id)movie;
/// Asked for another movie, by the name or the ID in the dictionary. Never asked here, as no movie acts on another.
- (nullable QTMovie *)externalMovie:(NSDictionary *)dictionary;
/// Told how far a long operation is, from 0 to 1: whether to go on.
- (BOOL)movie:(QTMovie *)movie shouldContinueOperation:(NSString *)op withPhase:(QTMovieOperationPhase)phase atPercent:(NSNumber *)percent withAttributes:(nullable NSDictionary *)attributes;
@end

/// A movie: tracks in time, which can be played, changed and saved.
@interface QTMovie : NSObject <NSCoding, NSCopying>
/// How long the movie is, in its own time scale.
- (QTTime)duration;
@end

@interface QTMovie (QTMovie_Initialization)
/// Whether a pasteboard has a movie.
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard;
/// Whether a file can be opened as a movie. It is tried.
+ (BOOL)canInitWithFile:(NSString *)fileName;
/// Whether an address can be opened as a movie. One on a network is judged by its name.
+ (BOOL)canInitWithURL:(NSURL *)url;
/// Whether what a data reference refers to can be opened as a movie.
+ (BOOL)canInitWithDataReference:(QTDataReference *)dataReference;
/// The ends of the names of files that can be opened: common ones, and others as asked.
+ (NSArray *)movieFileTypes:(QTMovieFileTypeOptions)types;
/// The ends of the names of all files that can be opened.
+ (NSArray *)movieUnfilteredFileTypes;
/// The pasteboard types a movie can be made from.
+ (NSArray *)movieUnfilteredPasteboardTypes;
/// The uniform type identifiers of files that can be opened: common ones, and others as asked.
+ (NSArray *)movieTypesWithOptions:(QTMovieFileTypeOptions)types;
/// An empty movie.
+ (nullable id)movie;
/// The movie in a file.
+ (nullable id)movieWithFile:(NSString *)fileName error:(NSError **)errorPtr;
/// The movie at an address.
+ (nullable id)movieWithURL:(NSURL *)url error:(NSError **)errorPtr;
/// The movie a data reference refers to.
+ (nullable id)movieWithDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr;
/// The movie on a pasteboard: its data, or in a file whose name is there.
+ (nullable id)movieWithPasteboard:(NSPasteboard *)pasteboard error:(NSError **)errorPtr;
/// A movie from its bytes.
+ (nullable id)movieWithData:(NSData *)data error:(NSError **)errorPtr;
/// A movie from the place the attributes name, with the others set.
+ (nullable id)movieWithAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
/// The movie of a name in the program's bundle.
+ (nullable id)movieNamed:(nullable NSString *)name error:(NSError **)errorPtr;
/// The movie in a file.
- (nullable instancetype)initWithFile:(NSString *)fileName error:(NSError **)errorPtr;
/// The movie at an address. One on a network is read while the program goes on.
- (nullable instancetype)initWithURL:(NSURL *)url error:(NSError **)errorPtr;
/// The movie a data reference refers to.
- (nullable instancetype)initWithDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr;
/// The movie on a pasteboard: its data, or in a file whose name is there.
- (nullable instancetype)initWithPasteboard:(NSPasteboard *)pasteboard error:(NSError **)errorPtr;
/// A movie from its bytes.
- (nullable instancetype)initWithData:(NSData *)data error:(NSError **)errorPtr;
/// A movie of a part of another, which can be edited.
- (nullable instancetype)initWithMovie:(QTMovie *)movie timeRange:(QTTimeRange)range error:(NSError **)errorPtr;
/// A movie from the place the attributes name, with the others set.
- (nullable instancetype)initWithAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
/// A movie of a part of this one, which can be edited.
- (nullable id)movieWithTimeRange:(QTTimeRange)range error:(NSError **)errorPtr;
/// An empty, editable movie saved to a file, which is made now.
- (nullable instancetype)initToWritableFile:(NSString *)filename error:(NSError **)errorPtr;
/// An empty, editable movie saved to memory of the program's.
- (nullable instancetype)initToWritableData:(NSMutableData *)data error:(NSError **)errorPtr;
/// An empty, editable movie saved where a data reference says.
- (nullable instancetype)initToWritableDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr;
/// Lets go of what the movie reads and plays. It is empty after.
- (void)invalidate;
@end

@interface QTMovie (QTMovie_Inspection)
/// Every attribute the movie has a value for.
- (NSDictionary *)movieAttributes;
/// Sets several attributes.
- (void)setMovieAttributes:(nullable NSDictionary *)attributes;
/// The value of an attribute, or nil without one.
- (nullable id)attributeForKey:(NSString *)attributeKey;
/// Sets an attribute. One that can't be set is left as it is.
- (void)setAttribute:(nullable id)value forKey:(NSString *)attributeKey;
/// The movie's tracks.
- (NSArray *)tracks;
/// The movie's tracks of a media type, one of the `QTMediaType` constants.
- (NSArray *)tracksOfMediaType:(NSString *)type;
@end

@interface QTMovie (QTMovie_Image)
/// The picture at the poster time.
- (nullable NSImage *)posterImage;
/// The picture showing now.
- (nullable NSImage *)currentFrameImage;
/// The picture at a time.
- (nullable NSImage *)frameImageAtTime:(QTTime)time;
/// The picture at a time, as the kind of image the attributes ask for, autoreleased.
- (nullable void *)frameImageAtTime:(QTTime)time withAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr NS_SWIFT_NOTHROW;
@end

@interface QTMovie (QTMovie_Format)
/// The movie as the bytes of a QuickTime file.
- (nullable NSData *)movieFormatRepresentation;
/// Writes the movie to a file, of the type the attributes give, and says whether it could.
- (BOOL)writeToFile:(NSString *)fileName withAttributes:(nullable NSDictionary *)attributes;
/// Writes the movie to a file, of the type the attributes give, and says whether it could.
- (BOOL)writeToFile:(NSString *)fileName withAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr NS_SWIFT_NOTHROW;
/// Whether the movie can be saved over what it was opened from.
- (BOOL)canUpdateMovieFile;
/// Saves the movie over what it was opened from.
- (BOOL)updateMovieFile;
@end

@interface QTMovie (QTMovie_Time)
/// Plays as soon as enough of the movie is there.
- (void)autoplay;
/// Plays from the current time, at the movie's preferred rate.
- (void)play;
/// Stops playing.
- (void)stop;
/// Where playback is.
- (QTTime)currentTime;
/// Goes to a time.
- (void)setCurrentTime:(QTTime)time;
/// Goes to the start.
- (void)gotoBeginning;
/// Goes to the end, and stops there unless the movie loops.
- (void)gotoEnd;
/// Goes to the next end of the selection, or the movie's end.
- (void)gotoNextSelectionPoint;
/// Goes to the end of the selection before, or the movie's start.
- (void)gotoPreviousSelectionPoint;
/// Goes to the poster time.
- (void)gotoPosterTime;
/// Shows the next picture.
- (void)stepForward;
/// Shows the picture before.
- (void)stepBackward;
@end

@interface QTMovie (QTMovie_PlaybackControl)
/// How fast the movie plays: 0 when stopped, below 0 backward.
- (float)rate;
/// Plays at a rate, or stops at 0.
- (void)setRate:(float)rate;
/// How loud it is, from 0 to 1.
- (float)volume;
/// Sets how loud it is, from 0 to 1.
- (void)setVolume:(float)volume;
/// Whether the movie is muted.
- (BOOL)muted;
/// Mutes the movie, or not, and keeps its volume.
- (void)setMuted:(BOOL)mute;
@end

@interface QTMovie (QTMovie_Selection)
/// Selects a range.
- (void)setSelection:(QTTimeRange)selection;
/// Where the selection starts.
- (QTTime)selectionStart;
/// Where the selection ends.
- (QTTime)selectionEnd;
/// How long the selection is.
- (QTTime)selectionDuration;
@end

@interface QTMovie (QTMovie_Editing)
/// Puts another movie's selection in place of this one's.
- (void)replaceSelectionWithSelectionFromMovie:(id)movie;
/// Puts another movie's selection at this one's end.
- (void)appendSelectionFromMovie:(id)movie;
/// Puts a part of a movie at a time, and moves what is there later.
- (void)insertSegmentOfMovie:(QTMovie *)movie timeRange:(QTTimeRange)range atTime:(QTTime)time;
/// Lays a part of a movie over a range, faster or slower to fill it.
- (void)insertSegmentOfMovie:(QTMovie *)movie fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
/// Puts time with nothing in it at a time.
- (void)insertEmptySegmentAt:(QTTimeRange)range;
/// Takes a range out, and moves what is after it earlier.
- (void)deleteSegment:(QTTimeRange)segment;
/// Makes a range last another time, faster or slower.
- (void)scaleSegment:(QTTimeRange)segment newDuration:(QTTime)newDuration;
/// Shows an image at the end for a time, with the codec and quality the attributes give.
- (void)addImage:(NSImage *)image forDuration:(QTTime)duration withAttributes:(nullable NSDictionary *)attributes;
/// Adds a track with a part of another in it, at a time.
- (nullable QTTrack *)insertSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time;
/// Adds a track with a part of another in it, faster or slower to fill a range.
- (nullable QTTrack *)insertSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
/// Takes a track out.
- (void)removeTrack:(QTTrack *)track;
/// Adds a track with a part of another in it, at a time.
- (nullable QTTrack *)trackByInsertingSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time;
/// Adds a track with a part of another in it, faster or slower to fill a range.
- (nullable QTTrack *)trackByInsertingSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
@end

@interface QTMovie (QTMovie_Delegate)
/// Who is asked about the movie.
- (nullable id)delegate;
/// Sets who is asked about the movie. It isn't retained.
- (void)setDelegate:(nullable id)delegate;
@end

@interface QTMovie (QTMovie_VisualSupport)
/// Works out the size for each aperture mode from the shape of the pixels.
- (void)generateApertureModeDimensions;
/// Takes the sizes for the aperture modes away.
- (void)removeApertureModeDimensions;
@end

@interface QTMovie (QTMovie_Threading)
/// Called on a thread before it uses movies.
+ (void)enterQTKitOnThread;
/// The same, for parts that aren't safe on every thread.
+ (void)enterQTKitOnThreadDisablingThreadSafetyProtection;
/// Called on a thread once it is done with movies.
+ (void)exitQTKitOnThread;
/// Has the movie play on this thread's run loop, unless it is attached to another thread.
- (BOOL)attachToCurrentThread;
/// Lets another thread take the movie over. False on a thread it isn't attached to.
- (BOOL)detachFromCurrentThread;
/// Sets whether the movie plays on by itself as its thread's run loop runs.
- (void)setIdling:(BOOL)state;
/// Whether the movie plays on by itself as its thread's run loop runs.
- (BOOL)isIdling;
@end

@interface QTMovie (QTMovie_Chapters)
/// Whether the movie has chapters.
- (BOOL)hasChapters;
/// How many chapters the movie has.
- (NSInteger)chapterCount;
/// A dictionary for each chapter, with its name and when it starts.
- (NSArray *)chapters;
/// Adds chapters from such dictionaries.
- (void)addChapters:(NSArray *)chapters withAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
/// Takes all chapters out. True also when there are none.
- (BOOL)removeChapters;
/// When the chapter of a number, from 0, starts.
- (QTTime)startTimeOfChapter:(NSInteger)chapterIndex;
/// The number, from 0, of the chapter at a time.
- (NSInteger)chapterIndexForTime:(QTTime)time;
@end

@interface QTMovie (QTMovie_MetadataReading)
/// The metadata every format has a name for, under those names.
- (NSArray *)commonMetadata;
/// The formats there is metadata in.
- (NSArray *)availableMetadataFormats;
/// The metadata in a format, as `QTMetadataItem` objects.
- (NSArray *)metadataForFormat:(NSString *)format;
@end

NS_ASSUME_NONNULL_END
