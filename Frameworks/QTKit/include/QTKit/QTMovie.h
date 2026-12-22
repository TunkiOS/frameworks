#import <AppKit/AppKit.h>
#import <QTKit/QTKitDefines.h>
#import <QTKit/QTTimeRange.h>

@class QTDataReference, QTTrack;

NS_ASSUME_NONNULL_BEGIN

QTKIT_EXTERN NSString * const QTMoviePasteboardType;
QTKIT_EXTERN NSString * const QTMovieEditabilityDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieEditedNotification;
QTKIT_EXTERN NSString * const QTMovieLoadStateDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieLoopModeDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieMessageStringPostedNotification;
QTKIT_EXTERN NSString * const QTMovieRateDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieSelectionDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieNaturalSizeDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieSizeDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieStatusStringPostedNotification;
QTKIT_EXTERN NSString * const QTMovieTimeDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieVolumeDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieDidEndNotification;
QTKIT_EXTERN NSString * const QTMovieChapterDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieChapterListDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieEnterFullScreenRequestNotification;
QTKIT_EXTERN NSString * const QTMovieExitFullScreenRequestNotification;
QTKIT_EXTERN NSString * const QTMovieCloseWindowRequestNotification;
QTKIT_EXTERN NSString * const QTMovieApertureModeDidChangeNotification;
QTKIT_EXTERN NSString * const QTMovieMessageNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieRateDidChangeNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieStatusFlagsNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieStatusCodeNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieStatusStringNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieTargetIDNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieTargetNameNotificationParameter;
QTKIT_EXTERN NSString * const QTMovieExport;
QTKIT_EXTERN NSString * const QTMovieExportType;
QTKIT_EXTERN NSString * const QTMovieFlatten;
QTKIT_EXTERN NSString * const QTMovieExportSettings;
QTKIT_EXTERN NSString * const QTMovieExportManufacturer;
QTKIT_EXTERN NSString * const QTAddImageCodecType;
QTKIT_EXTERN NSString * const QTAddImageCodecQuality;
QTKIT_EXTERN NSString * const QTMovieDataReferenceAttribute;
QTKIT_EXTERN NSString * const QTMoviePasteboardAttribute;
QTKIT_EXTERN NSString * const QTMovieDataAttribute;
QTKIT_EXTERN NSString * const QTMovieFileOffsetAttribute;
QTKIT_EXTERN NSString * const QTMovieDontInteractWithUserAttribute;
QTKIT_EXTERN NSString * const QTMovieResolveDataRefsAttribute;
QTKIT_EXTERN NSString * const QTMovieAskUnresolvedDataRefsAttribute;
QTKIT_EXTERN NSString * const QTMovieOpenAsyncOKAttribute;
QTKIT_EXTERN NSString * const QTMovieOpenAsyncRequiredAttribute;
QTKIT_EXTERN NSString * const QTMovieOpenForPlaybackAttribute;
QTKIT_EXTERN NSString * const QTMovieApertureModeAttribute;
QTKIT_EXTERN NSString * const QTMovieActiveSegmentAttribute;
QTKIT_EXTERN NSString * const QTMovieAutoAlternatesAttribute;
QTKIT_EXTERN NSString * const QTMovieCopyrightAttribute;
QTKIT_EXTERN NSString * const QTMovieCreationTimeAttribute;
QTKIT_EXTERN NSString * const QTMovieCurrentSizeAttribute;
QTKIT_EXTERN NSString * const QTMovieCurrentTimeAttribute;
QTKIT_EXTERN NSString * const QTMovieDataSizeAttribute;
QTKIT_EXTERN NSString * const QTMovieDelegateAttribute;
QTKIT_EXTERN NSString * const QTMovieDisplayNameAttribute;
QTKIT_EXTERN NSString * const QTMovieDurationAttribute;
QTKIT_EXTERN NSString * const QTMovieEditableAttribute;
QTKIT_EXTERN NSString * const QTMovieFileNameAttribute;
QTKIT_EXTERN NSString * const QTMovieHasApertureModeDimensionsAttribute;
QTKIT_EXTERN NSString * const QTMovieHasAudioAttribute;
QTKIT_EXTERN NSString * const QTMovieHasDurationAttribute;
QTKIT_EXTERN NSString * const QTMovieHasVideoAttribute;
QTKIT_EXTERN NSString * const QTMovieIsActiveAttribute;
QTKIT_EXTERN NSString * const QTMovieIsInteractiveAttribute;
QTKIT_EXTERN NSString * const QTMovieIsLinearAttribute;
QTKIT_EXTERN NSString * const QTMovieIsSteppableAttribute;
QTKIT_EXTERN NSString * const QTMovieLoadStateAttribute;
QTKIT_EXTERN NSString * const QTMovieLoadStateErrorAttribute;
QTKIT_EXTERN NSString * const QTMovieLoopsAttribute;
QTKIT_EXTERN NSString * const QTMovieLoopsBackAndForthAttribute;
QTKIT_EXTERN NSString * const QTMovieModificationTimeAttribute;
QTKIT_EXTERN NSString * const QTMovieMutedAttribute;
QTKIT_EXTERN NSString * const QTMovieNaturalSizeAttribute;
QTKIT_EXTERN NSString * const QTMoviePlaysAllFramesAttribute;
QTKIT_EXTERN NSString * const QTMoviePlaysSelectionOnlyAttribute;
QTKIT_EXTERN NSString * const QTMoviePosterTimeAttribute;
QTKIT_EXTERN NSString * const QTMoviePreferredMutedAttribute;
QTKIT_EXTERN NSString * const QTMoviePreferredRateAttribute;
QTKIT_EXTERN NSString * const QTMoviePreferredVolumeAttribute;
QTKIT_EXTERN NSString * const QTMoviePreviewModeAttribute;
QTKIT_EXTERN NSString * const QTMoviePreviewRangeAttribute;
QTKIT_EXTERN NSString * const QTMovieRateAttribute;
QTKIT_EXTERN NSString * const QTMovieSelectionAttribute;
QTKIT_EXTERN NSString * const QTMovieTimeScaleAttribute;
QTKIT_EXTERN NSString * const QTMovieURLAttribute;
QTKIT_EXTERN NSString * const QTMovieVolumeAttribute;
QTKIT_EXTERN NSString * const QTMovieRateChangesPreservePitchAttribute;
QTKIT_EXTERN NSString * const QTMovieApertureModeClassic;
QTKIT_EXTERN NSString * const QTMovieApertureModeClean;
QTKIT_EXTERN NSString * const QTMovieApertureModeProduction;
QTKIT_EXTERN NSString * const QTMovieApertureModeEncodedPixels;
QTKIT_EXTERN NSString * const QTMovieFrameImageSize;
QTKIT_EXTERN NSString * const QTMovieFrameImageType;
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeNSImage;
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCGImageRef;
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCIImage;
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCVPixelBufferRef;
QTKIT_EXTERN NSString * const QTMovieFrameImageTypeCVOpenGLTextureRef;
QTKIT_EXTERN NSString * const QTMovieFrameImageOpenGLContext;
QTKIT_EXTERN NSString * const QTMovieFrameImagePixelFormat;
QTKIT_EXTERN NSString * const QTMovieFrameImageRepresentationsType;
QTKIT_EXTERN NSString * const QTMovieFrameImageDeinterlaceFields;
QTKIT_EXTERN NSString * const QTMovieFrameImageHighQuality;
QTKIT_EXTERN NSString * const QTMovieFrameImageSingleField;
QTKIT_EXTERN NSString * const QTMovieFrameImageSessionMode;
QTKIT_EXTERN NSString * const QTMovieUneditableException;
QTKIT_EXTERN NSString * const QTDisallowedForInitializationPurposeException;
QTKIT_EXTERN NSString * const QTMovieChapterName;
QTKIT_EXTERN NSString * const QTMovieChapterStartTime;
QTKIT_EXTERN NSString * const QTMovieChapterTargetTrackAttribute;

typedef enum {
    QTIncludeStillImageTypes = 1,
    QTIncludeTranslatableTypes = 2,
    QTIncludeAggressiveTypes = 4,
    QTIncludeDynamicTypes = 8,
    QTIncludeCommonTypes = 0,
    QTIncludeAllTypes = 65535,
} QTMovieFileTypeOptions;

typedef enum {
    QTMovieOperationBeginPhase = 0,
    QTMovieOperationUpdatePercentPhase = 1,
    QTMovieOperationEndPhase = 2,
} QTMovieOperationPhase;

typedef NSInteger QTMovieLoadState;
enum {
    QTMovieLoadStateError = -1,
    QTMovieLoadStateLoading = 1000,
    QTMovieLoadStateLoaded = 2000,
    QTMovieLoadStatePlayable = 10000,
    QTMovieLoadStatePlaythroughOK = 20000,
    QTMovieLoadStateComplete = 100000,
};

@interface NSObject (QTMovie_Delegate)
- (BOOL)movie:(QTMovie *)movie linkToURL:(NSURL *)url;
- (BOOL)movieShouldLoadData:(nullable id)sender;
- (BOOL)movieShouldTask:(id)movie;
- (nullable QTMovie *)externalMovie:(NSDictionary *)dictionary;
- (BOOL)movie:(QTMovie *)movie shouldContinueOperation:(NSString *)op withPhase:(QTMovieOperationPhase)phase atPercent:(NSNumber *)percent withAttributes:(nullable NSDictionary *)attributes;
@end

@interface QTMovie : NSObject <NSCoding, NSCopying>
- (QTTime)duration;
@end

@interface QTMovie (QTMovie_Initialization)
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard;
+ (BOOL)canInitWithFile:(NSString *)fileName;
+ (BOOL)canInitWithURL:(NSURL *)url;
+ (BOOL)canInitWithDataReference:(QTDataReference *)dataReference;
+ (NSArray *)movieFileTypes:(QTMovieFileTypeOptions)types;
+ (NSArray *)movieUnfilteredFileTypes;
+ (NSArray *)movieUnfilteredPasteboardTypes;
+ (NSArray *)movieTypesWithOptions:(QTMovieFileTypeOptions)types;
+ (nullable id)movie;
+ (nullable id)movieWithFile:(NSString *)fileName error:(NSError **)errorPtr;
+ (nullable id)movieWithURL:(NSURL *)url error:(NSError **)errorPtr;
+ (nullable id)movieWithDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr;
+ (nullable id)movieWithPasteboard:(NSPasteboard *)pasteboard error:(NSError **)errorPtr;
+ (nullable id)movieWithData:(NSData *)data error:(NSError **)errorPtr;
+ (nullable id)movieWithAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
+ (nullable id)movieNamed:(nullable NSString *)name error:(NSError **)errorPtr;
- (nullable instancetype)initWithFile:(NSString *)fileName error:(NSError **)errorPtr;
- (nullable instancetype)initWithURL:(NSURL *)url error:(NSError **)errorPtr;
- (nullable instancetype)initWithDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr;
- (nullable instancetype)initWithPasteboard:(NSPasteboard *)pasteboard error:(NSError **)errorPtr;
- (nullable instancetype)initWithData:(NSData *)data error:(NSError **)errorPtr;
- (nullable instancetype)initWithMovie:(QTMovie *)movie timeRange:(QTTimeRange)range error:(NSError **)errorPtr;
- (nullable instancetype)initWithAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
- (nullable id)movieWithTimeRange:(QTTimeRange)range error:(NSError **)errorPtr;
- (nullable instancetype)initToWritableFile:(NSString *)filename error:(NSError **)errorPtr;
- (nullable instancetype)initToWritableData:(NSMutableData *)data error:(NSError **)errorPtr;
- (nullable instancetype)initToWritableDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr;
- (void)invalidate;
@end

@interface QTMovie (QTMovie_Inspection)
- (NSDictionary *)movieAttributes;
- (void)setMovieAttributes:(nullable NSDictionary *)attributes;
- (nullable id)attributeForKey:(NSString *)attributeKey;
- (void)setAttribute:(nullable id)value forKey:(NSString *)attributeKey;
- (NSArray *)tracks;
- (NSArray *)tracksOfMediaType:(NSString *)type;
@end

@interface QTMovie (QTMovie_Image)
- (nullable NSImage *)posterImage;
- (nullable NSImage *)currentFrameImage;
- (nullable NSImage *)frameImageAtTime:(QTTime)time;
- (nullable void *)frameImageAtTime:(QTTime)time withAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
@end

@interface QTMovie (QTMovie_Format)
- (nullable NSData *)movieFormatRepresentation;
- (BOOL)writeToFile:(NSString *)fileName withAttributes:(nullable NSDictionary *)attributes;
- (BOOL)writeToFile:(NSString *)fileName withAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
- (BOOL)canUpdateMovieFile;
- (BOOL)updateMovieFile;
@end

@interface QTMovie (QTMovie_Time)
- (void)autoplay;
- (void)play;
- (void)stop;
- (QTTime)currentTime;
- (void)setCurrentTime:(QTTime)time;
- (void)gotoBeginning;
- (void)gotoEnd;
- (void)gotoNextSelectionPoint;
- (void)gotoPreviousSelectionPoint;
- (void)gotoPosterTime;
- (void)stepForward;
- (void)stepBackward;
@end

@interface QTMovie (QTMovie_PlaybackControl)
- (float)rate;
- (void)setRate:(float)rate;
- (float)volume;
- (void)setVolume:(float)volume;
- (BOOL)muted;
- (void)setMuted:(BOOL)mute;
@end

@interface QTMovie (QTMovie_Selection)
- (void)setSelection:(QTTimeRange)selection;
- (QTTime)selectionStart;
- (QTTime)selectionEnd;
- (QTTime)selectionDuration;
@end

@interface QTMovie (QTMovie_Editing)
- (void)replaceSelectionWithSelectionFromMovie:(id)movie;
- (void)appendSelectionFromMovie:(id)movie;
- (void)insertSegmentOfMovie:(QTMovie *)movie timeRange:(QTTimeRange)range atTime:(QTTime)time;
- (void)insertSegmentOfMovie:(QTMovie *)movie fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
- (void)insertEmptySegmentAt:(QTTimeRange)range;
- (void)deleteSegment:(QTTimeRange)segment;
- (void)scaleSegment:(QTTimeRange)segment newDuration:(QTTime)newDuration;
- (void)addImage:(NSImage *)image forDuration:(QTTime)duration withAttributes:(nullable NSDictionary *)attributes;
- (nullable QTTrack *)insertSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time;
- (nullable QTTrack *)insertSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
- (void)removeTrack:(QTTrack *)track;
- (nullable QTTrack *)trackByInsertingSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time;
- (nullable QTTrack *)trackByInsertingSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange;
@end

@interface QTMovie (QTMovie_Delegate)
- (nullable id)delegate;
- (void)setDelegate:(nullable id)delegate;
@end

@interface QTMovie (QTMovie_VisualSupport)
- (void)generateApertureModeDimensions;
- (void)removeApertureModeDimensions;
@end

@interface QTMovie (QTMovie_Threading)
+ (void)enterQTKitOnThread;
+ (void)enterQTKitOnThreadDisablingThreadSafetyProtection;
+ (void)exitQTKitOnThread;
- (BOOL)attachToCurrentThread;
- (BOOL)detachFromCurrentThread;
- (void)setIdling:(BOOL)state;
- (BOOL)isIdling;
@end

@interface QTMovie (QTMovie_Chapters)
- (BOOL)hasChapters;
- (NSInteger)chapterCount;
- (NSArray *)chapters;
- (void)addChapters:(NSArray *)chapters withAttributes:(nullable NSDictionary *)attributes error:(NSError **)errorPtr;
- (BOOL)removeChapters;
- (QTTime)startTimeOfChapter:(NSInteger)chapterIndex;
- (NSInteger)chapterIndexForTime:(QTTime)time;
@end

@interface QTMovie (QTMovie_MetadataReading)
- (NSArray *)commonMetadata;
- (NSArray *)availableMetadataFormats;
- (NSArray *)metadataForFormat:(NSString *)format;
@end

NS_ASSUME_NONNULL_END
