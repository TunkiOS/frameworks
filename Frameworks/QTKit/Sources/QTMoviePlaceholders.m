// The members of QTMovie.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTMovie

- (QTTime)duration { QTKitPlaceholder("-[QTMovie duration]"); }
- (void)encodeWithCoder:(NSCoder *)coder { QTKitPlaceholder("-[QTMovie encodeWithCoder:]"); }
- (instancetype)initWithCoder:(NSCoder *)coder { QTKitPlaceholder("-[QTMovie initWithCoder:]"); }
- (id)copyWithZone:(NSZone *)zone { QTKitPlaceholder("-[QTMovie copyWithZone:]"); }

@end

@implementation QTMovie (QTMovie_Initialization)

+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard { QTKitPlaceholder("+[QTMovie canInitWithPasteboard:]"); }
+ (BOOL)canInitWithFile:(NSString *)fileName { QTKitPlaceholder("+[QTMovie canInitWithFile:]"); }
+ (BOOL)canInitWithURL:(NSURL *)url { QTKitPlaceholder("+[QTMovie canInitWithURL:]"); }
+ (BOOL)canInitWithDataReference:(QTDataReference *)dataReference { QTKitPlaceholder("+[QTMovie canInitWithDataReference:]"); }
+ (NSArray *)movieFileTypes:(QTMovieFileTypeOptions)types { QTKitPlaceholder("+[QTMovie movieFileTypes:]"); }
+ (NSArray *)movieUnfilteredFileTypes { QTKitPlaceholder("+[QTMovie movieUnfilteredFileTypes]"); }
+ (NSArray *)movieUnfilteredPasteboardTypes { QTKitPlaceholder("+[QTMovie movieUnfilteredPasteboardTypes]"); }
+ (NSArray *)movieTypesWithOptions:(QTMovieFileTypeOptions)types { QTKitPlaceholder("+[QTMovie movieTypesWithOptions:]"); }
+ (id)movie { QTKitPlaceholder("+[QTMovie movie]"); }
+ (id)movieWithFile:(NSString *)fileName error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieWithFile:error:]"); }
+ (id)movieWithURL:(NSURL *)url error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieWithURL:error:]"); }
+ (id)movieWithDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieWithDataReference:error:]"); }
+ (id)movieWithPasteboard:(NSPasteboard *)pasteboard error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieWithPasteboard:error:]"); }
+ (id)movieWithData:(NSData *)data error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieWithData:error:]"); }
+ (id)movieWithAttributes:(NSDictionary *)attributes error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieWithAttributes:error:]"); }
+ (id)movieNamed:(NSString *)name error:(NSError **)errorPtr { QTKitPlaceholder("+[QTMovie movieNamed:error:]"); }
- (instancetype)initWithFile:(NSString *)fileName error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithFile:error:]"); }
- (instancetype)initWithURL:(NSURL *)url error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithURL:error:]"); }
- (instancetype)initWithDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithDataReference:error:]"); }
- (instancetype)initWithPasteboard:(NSPasteboard *)pasteboard error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithPasteboard:error:]"); }
- (instancetype)initWithData:(NSData *)data error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithData:error:]"); }
- (instancetype)initWithMovie:(QTMovie *)movie timeRange:(QTTimeRange)range error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithMovie:timeRange:error:]"); }
- (instancetype)initWithAttributes:(NSDictionary *)attributes error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initWithAttributes:error:]"); }
- (id)movieWithTimeRange:(QTTimeRange)range error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie movieWithTimeRange:error:]"); }
- (instancetype)initToWritableFile:(NSString *)filename error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initToWritableFile:error:]"); }
- (instancetype)initToWritableData:(NSMutableData *)data error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initToWritableData:error:]"); }
- (instancetype)initToWritableDataReference:(QTDataReference *)dataReference error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie initToWritableDataReference:error:]"); }
- (void)invalidate { QTKitPlaceholder("-[QTMovie invalidate]"); }

@end

@implementation QTMovie (QTMovie_Inspection)

- (NSDictionary *)movieAttributes { QTKitPlaceholder("-[QTMovie movieAttributes]"); }
- (void)setMovieAttributes:(NSDictionary *)attributes { QTKitPlaceholder("-[QTMovie setMovieAttributes:]"); }
- (id)attributeForKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTMovie attributeForKey:]"); }
- (void)setAttribute:(id)value forKey:(NSString *)attributeKey { QTKitPlaceholder("-[QTMovie setAttribute:forKey:]"); }
- (NSArray *)tracks { QTKitPlaceholder("-[QTMovie tracks]"); }
- (NSArray *)tracksOfMediaType:(NSString *)type { QTKitPlaceholder("-[QTMovie tracksOfMediaType:]"); }

@end

@implementation QTMovie (QTMovie_Image)

- (NSImage *)posterImage { QTKitPlaceholder("-[QTMovie posterImage]"); }
- (NSImage *)currentFrameImage { QTKitPlaceholder("-[QTMovie currentFrameImage]"); }
- (NSImage *)frameImageAtTime:(QTTime)time { QTKitPlaceholder("-[QTMovie frameImageAtTime:]"); }
- (void *)frameImageAtTime:(QTTime)time withAttributes:(NSDictionary *)attributes error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie frameImageAtTime:withAttributes:error:]"); }

@end

@implementation QTMovie (QTMovie_Format)

- (NSData *)movieFormatRepresentation { QTKitPlaceholder("-[QTMovie movieFormatRepresentation]"); }
- (BOOL)writeToFile:(NSString *)fileName withAttributes:(NSDictionary *)attributes { QTKitPlaceholder("-[QTMovie writeToFile:withAttributes:]"); }
- (BOOL)writeToFile:(NSString *)fileName withAttributes:(NSDictionary *)attributes error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie writeToFile:withAttributes:error:]"); }
- (BOOL)canUpdateMovieFile { QTKitPlaceholder("-[QTMovie canUpdateMovieFile]"); }
- (BOOL)updateMovieFile { QTKitPlaceholder("-[QTMovie updateMovieFile]"); }

@end

@implementation QTMovie (QTMovie_Time)

- (void)autoplay { QTKitPlaceholder("-[QTMovie autoplay]"); }
- (void)play { QTKitPlaceholder("-[QTMovie play]"); }
- (void)stop { QTKitPlaceholder("-[QTMovie stop]"); }
- (QTTime)currentTime { QTKitPlaceholder("-[QTMovie currentTime]"); }
- (void)setCurrentTime:(QTTime)time { QTKitPlaceholder("-[QTMovie setCurrentTime:]"); }
- (void)gotoBeginning { QTKitPlaceholder("-[QTMovie gotoBeginning]"); }
- (void)gotoEnd { QTKitPlaceholder("-[QTMovie gotoEnd]"); }
- (void)gotoNextSelectionPoint { QTKitPlaceholder("-[QTMovie gotoNextSelectionPoint]"); }
- (void)gotoPreviousSelectionPoint { QTKitPlaceholder("-[QTMovie gotoPreviousSelectionPoint]"); }
- (void)gotoPosterTime { QTKitPlaceholder("-[QTMovie gotoPosterTime]"); }
- (void)stepForward { QTKitPlaceholder("-[QTMovie stepForward]"); }
- (void)stepBackward { QTKitPlaceholder("-[QTMovie stepBackward]"); }

@end

@implementation QTMovie (QTMovie_PlaybackControl)

- (float)rate { QTKitPlaceholder("-[QTMovie rate]"); }
- (void)setRate:(float)rate { QTKitPlaceholder("-[QTMovie setRate:]"); }
- (float)volume { QTKitPlaceholder("-[QTMovie volume]"); }
- (void)setVolume:(float)volume { QTKitPlaceholder("-[QTMovie setVolume:]"); }
- (BOOL)muted { QTKitPlaceholder("-[QTMovie muted]"); }
- (void)setMuted:(BOOL)mute { QTKitPlaceholder("-[QTMovie setMuted:]"); }

@end

@implementation QTMovie (QTMovie_Selection)

- (void)setSelection:(QTTimeRange)selection { QTKitPlaceholder("-[QTMovie setSelection:]"); }
- (QTTime)selectionStart { QTKitPlaceholder("-[QTMovie selectionStart]"); }
- (QTTime)selectionEnd { QTKitPlaceholder("-[QTMovie selectionEnd]"); }
- (QTTime)selectionDuration { QTKitPlaceholder("-[QTMovie selectionDuration]"); }

@end

@implementation QTMovie (QTMovie_Editing)

- (void)replaceSelectionWithSelectionFromMovie:(id)movie { QTKitPlaceholder("-[QTMovie replaceSelectionWithSelectionFromMovie:]"); }
- (void)appendSelectionFromMovie:(id)movie { QTKitPlaceholder("-[QTMovie appendSelectionFromMovie:]"); }
- (void)insertSegmentOfMovie:(QTMovie *)movie timeRange:(QTTimeRange)range atTime:(QTTime)time { QTKitPlaceholder("-[QTMovie insertSegmentOfMovie:timeRange:atTime:]"); }
- (void)insertSegmentOfMovie:(QTMovie *)movie fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange { QTKitPlaceholder("-[QTMovie insertSegmentOfMovie:fromRange:scaledToRange:]"); }
- (void)insertEmptySegmentAt:(QTTimeRange)range { QTKitPlaceholder("-[QTMovie insertEmptySegmentAt:]"); }
- (void)deleteSegment:(QTTimeRange)segment { QTKitPlaceholder("-[QTMovie deleteSegment:]"); }
- (void)scaleSegment:(QTTimeRange)segment newDuration:(QTTime)newDuration { QTKitPlaceholder("-[QTMovie scaleSegment:newDuration:]"); }
- (void)addImage:(NSImage *)image forDuration:(QTTime)duration withAttributes:(NSDictionary *)attributes { QTKitPlaceholder("-[QTMovie addImage:forDuration:withAttributes:]"); }
- (QTTrack *)insertSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time { QTKitPlaceholder("-[QTMovie insertSegmentOfTrack:timeRange:atTime:]"); }
- (QTTrack *)insertSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange { QTKitPlaceholder("-[QTMovie insertSegmentOfTrack:fromRange:scaledToRange:]"); }
- (void)removeTrack:(QTTrack *)track { QTKitPlaceholder("-[QTMovie removeTrack:]"); }
- (QTTrack *)trackByInsertingSegmentOfTrack:(QTTrack *)track timeRange:(QTTimeRange)range atTime:(QTTime)time { QTKitPlaceholder("-[QTMovie trackByInsertingSegmentOfTrack:timeRange:atTime:]"); }
- (QTTrack *)trackByInsertingSegmentOfTrack:(QTTrack *)track fromRange:(QTTimeRange)srcRange scaledToRange:(QTTimeRange)dstRange { QTKitPlaceholder("-[QTMovie trackByInsertingSegmentOfTrack:fromRange:scaledToRange:]"); }

@end

@implementation QTMovie (QTMovie_Delegate)

- (id)delegate { QTKitPlaceholder("-[QTMovie delegate]"); }
- (void)setDelegate:(id)delegate { QTKitPlaceholder("-[QTMovie setDelegate:]"); }

@end

@implementation QTMovie (QTMovie_VisualSupport)

- (void)generateApertureModeDimensions { QTKitPlaceholder("-[QTMovie generateApertureModeDimensions]"); }
- (void)removeApertureModeDimensions { QTKitPlaceholder("-[QTMovie removeApertureModeDimensions]"); }

@end

@implementation QTMovie (QTMovie_Threading)

+ (void)enterQTKitOnThread { QTKitPlaceholder("+[QTMovie enterQTKitOnThread]"); }
+ (void)enterQTKitOnThreadDisablingThreadSafetyProtection { QTKitPlaceholder("+[QTMovie enterQTKitOnThreadDisablingThreadSafetyProtection]"); }
+ (void)exitQTKitOnThread { QTKitPlaceholder("+[QTMovie exitQTKitOnThread]"); }
- (BOOL)attachToCurrentThread { QTKitPlaceholder("-[QTMovie attachToCurrentThread]"); }
- (BOOL)detachFromCurrentThread { QTKitPlaceholder("-[QTMovie detachFromCurrentThread]"); }
- (void)setIdling:(BOOL)state { QTKitPlaceholder("-[QTMovie setIdling:]"); }
- (BOOL)isIdling { QTKitPlaceholder("-[QTMovie isIdling]"); }

@end

@implementation QTMovie (QTMovie_Chapters)

- (BOOL)hasChapters { QTKitPlaceholder("-[QTMovie hasChapters]"); }
- (NSInteger)chapterCount { QTKitPlaceholder("-[QTMovie chapterCount]"); }
- (NSArray *)chapters { QTKitPlaceholder("-[QTMovie chapters]"); }
- (void)addChapters:(NSArray *)chapters withAttributes:(NSDictionary *)attributes error:(NSError **)errorPtr { QTKitPlaceholder("-[QTMovie addChapters:withAttributes:error:]"); }
- (BOOL)removeChapters { QTKitPlaceholder("-[QTMovie removeChapters]"); }
- (QTTime)startTimeOfChapter:(NSInteger)chapterIndex { QTKitPlaceholder("-[QTMovie startTimeOfChapter:]"); }
- (NSInteger)chapterIndexForTime:(QTTime)time { QTKitPlaceholder("-[QTMovie chapterIndexForTime:]"); }

@end

@implementation QTMovie (QTMovie_MetadataReading)

- (NSArray *)commonMetadata { QTKitPlaceholder("-[QTMovie commonMetadata]"); }
- (NSArray *)availableMetadataFormats { QTKitPlaceholder("-[QTMovie availableMetadataFormats]"); }
- (NSArray *)metadataForFormat:(NSString *)format { QTKitPlaceholder("-[QTMovie metadataForFormat:]"); }

@end
