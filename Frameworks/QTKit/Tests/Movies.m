// Tests movies, tracks and media through the Objective-C interface. The expectations are what
// the documentation says; the media is made here, with the framework itself or byte by byte.
#import <AppKit/AppKit.h>
#import <CoreImage/CoreImage.h>
#import <CoreVideo/CoreVideo.h>
#import <OpenGL/OpenGL.h>
#import <QTKit/QTKit.h>

static int failures;
#define CHECK(...) do { @autoreleasepool { if (!(__VA_ARGS__)) { fprintf(stderr, "%s:%d: failed: %s\n", __FILE_NAME__, __LINE__, #__VA_ARGS__); failures++; } } } while (0)
#define RAISES(exception, ...) do { NSString *raised = nil; \
    @try { __VA_ARGS__; } @catch (NSException *caught) { raised = caught.name; } \
    if (![raised isEqualToString:exception]) { fprintf(stderr, "%s:%d: raised %s: %s\n", __FILE_NAME__, __LINE__, raised.UTF8String, #__VA_ARGS__); failures++; } } while (0)

static NSString *folder;
static NSString *file(NSString *name) { return [folder stringByAppendingPathComponent:name]; }

static QTTime at(long long value) { return QTMakeTime(value, 600); }
static QTTimeRange from(long long start, long long duration) { return QTMakeTimeRange(at(start), at(duration)); }
/// A time in sixths of a hundredth of a second, whatever its scale.
static long long units(QTTime time) { return llround((double)time.timeValue * 600 / time.timeScale); }
static long long length(QTMovie *movie) { return units(movie.duration); }

static BOOL near(double a, double b, double by) { return fabs(a - b) <= by; }

/// Runs the run loop until something is true, for at most ten seconds.
static BOOL eventually(BOOL (^condition)(void)) {
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:10];
    while (!condition()) {
        if (end.timeIntervalSinceNow < 0) return NO;
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
    }
    return YES;
}

static NSImage *plain(NSColor *color, CGFloat width, CGFloat height) {
    return [NSImage imageWithSize:NSMakeSize(width, height) flipped:NO drawingHandler:^BOOL(NSRect box) {
        [color set];
        NSRectFill(box);
        return YES;
    }];
}

/// The bytes of a still image's file.
static NSData *still(NSBitmapImageFileType type) {
    NSBitmapImageRep *picture = [NSBitmapImageRep imageRepWithData:plain(NSColor.greenColor, 64, 48).TIFFRepresentation];
    return [picture representationUsingType:type properties:@{}];
}

/// Which of red, green and blue an image's middle has most of, or `-` for black.
static char tint(CGImageRef image) {
    if (!image) return '?';
    uint8_t pixel[4] = {0};
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef context = CGBitmapContextCreate(pixel, 1, 1, 8, 4, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    CGFloat width = CGImageGetWidth(image), height = CGImageGetHeight(image);
    CGContextDrawImage(context, CGRectMake(-width / 2, -height / 2, width, height), image);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    if (pixel[0] < 60 && pixel[1] < 60 && pixel[2] < 60) return '-';
    return pixel[0] > pixel[1] && pixel[0] > pixel[2] ? 'r' : pixel[1] > pixel[2] ? 'g' : 'b';
}

static char tintOf(NSImage *image) { return tint([image CGImageForProposedRect:NULL context:nil hints:nil]); }

/// The names of the notifications posted for an object while a block runs.
static NSArray<NSString *> *posted(id object, void (^block)(void)) {
    NSMutableArray *names = [NSMutableArray array];
    id token = [NSNotificationCenter.defaultCenter addObserverForName:nil object:object queue:nil usingBlock:^(NSNotification *note) { [names addObject:note.name]; }];
    block();
    [NSNotificationCenter.defaultCenter removeObserver:token];
    return names;
}

/// A sound file: a second of a 440 Hz tone, 16-bit, stereo, at 44.1 kHz.
static NSData *tone(void) {
    const uint32_t rate = 44100, bytes = rate * 4;
    NSMutableData *data = [NSMutableData data];
    void (^text)(const char *) = ^(const char *code) { [data appendBytes:code length:4]; };
    void (^wide)(uint32_t) = ^(uint32_t value) { value = NSSwapHostIntToLittle(value); [data appendBytes:&value length:4]; };
    void (^narrow)(uint16_t) = ^(uint16_t value) { value = NSSwapHostShortToLittle(value); [data appendBytes:&value length:2]; };
    text("RIFF"); wide(36 + bytes); text("WAVE"); text("fmt "); wide(16); narrow(1); narrow(2); wide(rate); wide(rate * 4); narrow(4); narrow(16);
    text("data"); wide(bytes);
    for (uint32_t i = 0; i < rate; i++) {
        uint16_t sample = (uint16_t)(int16_t)(8000 * sin(2 * M_PI * 440 * i / rate));
        narrow(sample); narrow(sample);
    }
    return data;
}

/// An editable movie: a second each of red, green and blue.
static QTMovie *colors(void) {
    QTMovie *movie = [[QTMovie alloc] initToWritableData:[NSMutableData data] error:NULL];
    for (NSColor *color in @[NSColor.redColor, NSColor.greenColor, NSColor.blueColor]) {
        [movie addImage:plain(color, 64, 48) forDuration:at(600) withAttributes:@{QTAddImageCodecType: @"jpeg", QTAddImageCodecQuality: @(codecHighQuality)}];
    }
    return movie;
}

@interface Watcher : NSObject
@property NSMutableArray<NSNumber *> *phases;
@property NSUInteger tasks;
@property BOOL refuses, takesOver;
@end

@implementation Watcher
- (BOOL)movie:(QTMovie *)movie shouldContinueOperation:(NSString *)operation withPhase:(QTMovieOperationPhase)phase atPercent:(NSNumber *)percent withAttributes:(NSDictionary *)attributes {
    if (!self.phases) self.phases = [NSMutableArray array];
    [self.phases addObject:@(phase)];
    return !self.refuses;
}
- (BOOL)movieShouldTask:(id)movie {
    self.tasks++;
    return self.takesOver;
}
@end

static void testOpening(void) {
    NSString *path = file(@"colors.mov");
    CHECK([colors() writeToFile:path withAttributes:@{QTMovieFlatten: @YES}]);
    NSData *data = [NSData dataWithContentsOfFile:path];
    NSURL *url = [NSURL fileURLWithPath:path];
    QTDataReference *reference = [QTDataReference dataReferenceWithReferenceToFile:path];
    NSString *text = file(@"notes.txt");
    [@"Not a movie, whatever it is opened as." writeToFile:text atomically:YES encoding:NSUTF8StringEncoding error:NULL];

    CHECK([QTMovie canInitWithFile:path]);
    CHECK([QTMovie canInitWithURL:url]);
    CHECK([QTMovie canInitWithDataReference:reference]);
    CHECK([QTMovie canInitWithDataReference:[QTDataReference dataReferenceWithReferenceToData:data]]);
    CHECK(![QTMovie canInitWithFile:text]);
    CHECK(![QTMovie canInitWithFile:file(@"missing.mov")]);
    CHECK(![QTMovie canInitWithURL:[NSURL URLWithString:@"mailto:nobody@example.invalid"]]);
    CHECK([[QTMovie movieFileTypes:QTIncludeCommonTypes] containsObject:@"mov"]);
    CHECK([[QTMovie movieUnfilteredFileTypes] containsObject:@"mov"]);
    CHECK([[QTMovie movieUnfilteredPasteboardTypes] containsObject:QTMoviePasteboardType]);
    CHECK([[QTMovie movieTypesWithOptions:QTIncludeCommonTypes] containsObject:@"com.apple.quicktime-movie"]);

    NSError *error = nil;
    for (QTMovie *movie in @[
        [QTMovie movieWithFile:path error:&error] ?: NSNull.null,
        [QTMovie movieWithURL:url error:&error] ?: NSNull.null,
        [QTMovie movieWithData:data error:&error] ?: NSNull.null,
        [QTMovie movieWithDataReference:reference error:&error] ?: NSNull.null,
        [QTMovie movieWithDataReference:[QTDataReference dataReferenceWithReferenceToData:data name:@"colors.mov" MIMEType:nil] error:&error] ?: NSNull.null,
        [QTMovie movieWithAttributes:@{QTMovieFileNameAttribute: path} error:&error] ?: NSNull.null,
    ]) {
        CHECK([movie isKindOfClass:QTMovie.class]);
        if (![movie isKindOfClass:QTMovie.class]) continue;
        CHECK(length(movie) == 1800);
        CHECK(movie.tracks.count == 1);
        CHECK([[movie attributeForKey:QTMovieLoadStateAttribute] longValue] == QTMovieLoadStateComplete);
        CHECK(tintOf([movie frameImageAtTime:at(900)]) == 'g');
        // An opened movie can't be edited until it is made so.
        CHECK(![[movie attributeForKey:QTMovieEditableAttribute] boolValue]);
        RAISES(QTMovieUneditableException, [movie deleteSegment:from(0, 600)]);
        RAISES(QTMovieUneditableException, [movie.tracks[0] deleteSegment:from(0, 600)]);
    }

    NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
    CHECK(![QTMovie canInitWithPasteboard:pasteboard]);
    [pasteboard declareTypes:@[QTMoviePasteboardType] owner:nil];
    [pasteboard setData:data forType:QTMoviePasteboardType];
    CHECK([QTMovie canInitWithPasteboard:pasteboard]);
    CHECK(length([QTMovie movieWithPasteboard:pasteboard error:NULL]) == 1800);
    [pasteboard clearContents];
    [pasteboard writeObjects:@[url]];
    CHECK([QTMovie canInitWithPasteboard:pasteboard]);
    CHECK(length([[QTMovie alloc] initWithPasteboard:pasteboard error:NULL]) == 1800);
    [pasteboard releaseGlobally];

    // A movie that starts part of the way into a file.
    NSMutableData *shifted = [NSMutableData dataWithLength:512];
    [shifted appendData:data];
    [shifted writeToFile:file(@"shifted.mov") atomically:YES];
    CHECK(length([QTMovie movieWithAttributes:@{QTMovieFileNameAttribute: file(@"shifted.mov"), QTMovieFileOffsetAttribute: @512LL} error:&error]) == 1800);

    // Other attributes are set on the movie that is opened.
    Watcher *delegate = [Watcher new];
    QTMovie *movie = [QTMovie movieWithAttributes:@{
        QTMovieURLAttribute: url, QTMovieEditableAttribute: @YES, QTMovieLoopsAttribute: @YES, QTMovieVolumeAttribute: @0.5f, QTMovieDelegateAttribute: delegate,
    } error:&error];
    CHECK([[movie attributeForKey:QTMovieEditableAttribute] boolValue] && [[movie attributeForKey:QTMovieLoopsAttribute] boolValue]);
    CHECK(near(movie.volume, 0.5, 0.001) && movie.delegate == delegate);

    // Opening while the program goes on.
    __block QTMovie *later = nil;
    NSMutableArray *states = [NSMutableArray array];
    id token = [NSNotificationCenter.defaultCenter addObserverForName:QTMovieLoadStateDidChangeNotification object:nil queue:nil usingBlock:^(NSNotification *note) {
        [states addObject:[note.object attributeForKey:QTMovieLoadStateAttribute]];
    }];
    later = [QTMovie movieWithAttributes:@{QTMovieFileNameAttribute: path, QTMovieOpenAsyncRequiredAttribute: @YES} error:&error];
    CHECK([[later attributeForKey:QTMovieLoadStateAttribute] longValue] == QTMovieLoadStateLoading);
    [later autoplay];
    CHECK(later.rate == 0);
    CHECK(eventually(^{ return (BOOL)([[later attributeForKey:QTMovieLoadStateAttribute] longValue] == QTMovieLoadStateComplete); }));
    CHECK([states.lastObject longValue] == QTMovieLoadStateComplete);
    CHECK(length(later) == 1800 && later.rate == 1);
    [later stop];
    later = [QTMovie movieWithAttributes:@{QTMovieFileNameAttribute: text, QTMovieOpenAsyncRequiredAttribute: @YES} error:&error];
    CHECK(eventually(^{ return (BOOL)([[later attributeForKey:QTMovieLoadStateAttribute] longValue] == QTMovieLoadStateError); }));
    CHECK([[later attributeForKey:QTMovieLoadStateErrorAttribute] isKindOfClass:NSError.class]);
    [NSNotificationCenter.defaultCenter removeObserver:token];

    // Things that aren't movies.
    for (NSString *wrong in @[text, file(@"missing.mov")]) {
        error = nil;
        CHECK([QTMovie movieWithFile:wrong error:&error] == nil);
        CHECK(error.code != 0 && error.localizedDescription.length > 0);
        CHECK([QTMovie movieWithFile:wrong error:NULL] == nil);
    }
    error = nil;
    CHECK([QTMovie movieNamed:@"No Such Movie" error:&error] == nil && error);
    error = nil;
    CHECK([QTMovie movieWithData:NSData.data error:&error] == nil && error);

    // A still image is a movie of one picture, which shows for a second. They are listed when asked for.
    [still(NSBitmapImageFileTypeJPEG) writeToFile:file(@"still.jpg") atomically:YES];
    [still(NSBitmapImageFileTypePNG) writeToFile:file(@"still.png") atomically:YES];
    for (NSString *name in @[@"still.jpg", @"still.png"]) {
        QTMovie *picture = [QTMovie movieWithFile:file(name) error:NULL];
        CHECK([QTMovie canInitWithFile:file(name)] && picture.tracks.count == 1 && length(picture) == 600);
        CHECK([[picture attributeForKey:QTMovieHasVideoAttribute] boolValue] && ![[picture attributeForKey:QTMovieHasAudioAttribute] boolValue]);
        CHECK(NSEqualSizes([[picture attributeForKey:QTMovieNaturalSizeAttribute] sizeValue], NSMakeSize(64, 48)));
    }
    CHECK([[QTMovie movieFileTypes:QTIncludeStillImageTypes] containsObject:@"jpg"]);
    CHECK(![[QTMovie movieFileTypes:QTIncludeCommonTypes] containsObject:@"jpg"]);

    QTMovie *empty = [QTMovie movie];
    CHECK(empty && empty.duration.timeValue == 0 && empty.tracks.count == 0);
}

static void testAttributes(void) {
    QTMovie *movie = colors();
    CHECK(NSEqualSizes([[movie attributeForKey:QTMovieNaturalSizeAttribute] sizeValue], NSMakeSize(64, 48)));
    CHECK(NSEqualSizes([[movie attributeForKey:QTMovieCurrentSizeAttribute] sizeValue], NSMakeSize(64, 48)));
    CHECK([[movie attributeForKey:QTMovieHasVideoAttribute] boolValue] && ![[movie attributeForKey:QTMovieHasAudioAttribute] boolValue]);
    CHECK(units([[movie attributeForKey:QTMovieDurationAttribute] QTTimeValue]) == 1800);
    CHECK([movie attributeForKey:@"no such attribute"] == nil);
    // Its pitch goes with the rate, unless it is to be kept.
    CHECK(![[movie attributeForKey:QTMovieRateChangesPreservePitchAttribute] boolValue]);
    [movie setAttribute:@YES forKey:QTMovieRateChangesPreservePitchAttribute];
    CHECK([[movie attributeForKey:QTMovieRateChangesPreservePitchAttribute] boolValue]);

    NSDate *made = [NSDate dateWithTimeIntervalSince1970:1000000000];
    QTTimeRange preview = from(300, 600);
    NSDictionary *set = @{
        QTMovieCreationTimeAttribute: made, QTMovieCopyrightAttribute: @"Nobody", QTMovieDisplayNameAttribute: @"Colors",
        QTMoviePosterTimeAttribute: [NSValue valueWithQTTime:at(700)], QTMoviePreviewRangeAttribute: [NSValue valueWithQTTimeRange:preview],
        QTMoviePreferredRateAttribute: @2.0f, QTMoviePreferredVolumeAttribute: @0.25f, QTMovieCurrentSizeAttribute: [NSValue valueWithSize:NSMakeSize(128, 96)],
        QTMovieSelectionAttribute: [NSValue valueWithQTTimeRange:from(600, 600)], QTMovieMutedAttribute: @YES, QTMovieIsActiveAttribute: @NO,
        QTMovieApertureModeAttribute: QTMovieApertureModeProduction,
    };
    movie.movieAttributes = set;
    NSDictionary *read = movie.movieAttributes;
    for (NSString *key in set) {
        if ([key isEqualToString:QTMoviePosterTimeAttribute]) CHECK(units([read[key] QTTimeValue]) == 700);
        else if ([key isEqualToString:QTMoviePreviewRangeAttribute]) CHECK(units([read[key] QTTimeRangeValue].time) == 300 && units([read[key] QTTimeRangeValue].duration) == 600);
        else if ([key isEqualToString:QTMovieSelectionAttribute]) CHECK(units([read[key] QTTimeRangeValue].time) == 600);
        else CHECK([read[key] isEqual:set[key]]);
    }
    CHECK(tintOf(movie.posterImage) == 'g');
    CHECK(units(movie.selectionStart) == 600 && units(movie.selectionEnd) == 1200 && units(movie.selectionDuration) == 600);

    // A value of the wrong kind, or an attribute that can't be set, changes nothing.
    [movie setAttribute:@"three" forKey:QTMoviePosterTimeAttribute];
    [movie setAttribute:[NSValue valueWithSize:NSMakeSize(1, 2)] forKey:QTMoviePosterTimeAttribute];
    [movie setAttribute:@"three" forKey:QTMovieVolumeAttribute];
    [movie setAttribute:@NO forKey:QTMovieHasVideoAttribute];
    CHECK(units([[movie attributeForKey:QTMoviePosterTimeAttribute] QTTimeValue]) == 700);
    CHECK([[movie attributeForKey:QTMovieHasVideoAttribute] boolValue]);

    // The two ways to loop exclude each other.
    [movie setAttribute:@YES forKey:QTMovieLoopsAttribute];
    [movie setAttribute:@YES forKey:QTMovieLoopsBackAndForthAttribute];
    CHECK(![[movie attributeForKey:QTMovieLoopsAttribute] boolValue] && [[movie attributeForKey:QTMovieLoopsBackAndForthAttribute] boolValue]);

    // What a program set is in the file, and in copies and archives.
    CHECK([movie writeToFile:file(@"attributes.mov") withAttributes:nil]);
    QTMovie *opened = [QTMovie movieWithFile:file(@"attributes.mov") error:NULL];
    QTMovie *archived = nil;
    @autoreleasepool {
        NSKeyedArchiver *archiver = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO];
        [archiver encodeObject:movie forKey:@"root"];
        [archiver finishEncoding];
        NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:archiver.encodedData error:NULL];
        unarchiver.requiresSecureCoding = NO;
        archived = [unarchiver decodeObjectForKey:@"root"];
    }
    for (QTMovie *other in @[opened ?: NSNull.null, [movie copy], archived ?: NSNull.null]) {
        CHECK([other isKindOfClass:QTMovie.class] && other != movie);
        if (![other isKindOfClass:QTMovie.class]) continue;
        CHECK(length(other) == 1800);
        CHECK(units([[other attributeForKey:QTMoviePosterTimeAttribute] QTTimeValue]) == 700);
        CHECK([[other attributeForKey:QTMoviePreferredRateAttribute] floatValue] == 2);
        CHECK([[other attributeForKey:QTMovieDisplayNameAttribute] isEqual:@"Colors"]);
        CHECK([[other attributeForKey:QTMovieCreationTimeAttribute] isEqual:made]);
    }
    CHECK([[opened attributeForKey:QTMovieFileNameAttribute] isEqual:file(@"attributes.mov")]);
    CHECK([[[opened attributeForKey:QTMovieURLAttribute] path] isEqual:file(@"attributes.mov")]);
    CHECK([[[opened attributeForKey:QTMovieDataReferenceAttribute] referenceFile] isEqual:file(@"attributes.mov")]);
    CHECK([[opened attributeForKey:QTMovieDataSizeAttribute] longLongValue] > 0);
}

static void testTracks(void) {
    QTMovie *movie = colors();
    NSError *error = nil;
    QTMovie *sound = [QTMovie movieWithData:tone() error:&error];
    CHECK(sound && near(length(sound), 600, 1));
    CHECK([[sound attributeForKey:QTMovieHasAudioAttribute] boolValue]);
    CHECK([[sound.tracks[0] media] hasCharacteristic:QTMediaCharacteristicAudio]);
    CHECK([[sound.tracks[0] attributeForKey:QTTrackFormatSummaryAttribute] length] > 0);

    QTTrack *added = [movie insertSegmentOfTrack:sound.tracks[0] timeRange:from(0, 600) atTime:at(600)];
    CHECK(added && added.movie == movie && movie.tracks.count == 2);
    CHECK([movie tracksOfMediaType:QTMediaTypeSound].count == 1 && [movie tracksOfMediaType:QTMediaTypeSound][0] == added);
    CHECK([movie tracksOfMediaType:QTMediaTypeText].count == 0);
    CHECK(units([[added attributeForKey:QTTrackRangeAttribute] QTTimeRangeValue].time) == 600);
    CHECK(near(units([[added attributeForKey:QTTrackRangeAttribute] QTTimeRangeValue].duration), 600, 1));

    QTTrack *video = [movie tracksOfMediaType:QTMediaTypeVideo][0];
    CHECK([movie tracksOfMediaType:QTMediaTypeVideo][0] == video);
    CHECK([[video attributeForKey:QTTrackMediaTypeAttribute] isEqual:QTMediaTypeVideo]);
    CHECK(![[video attributeForKey:QTTrackIDAttribute] isEqual:[added attributeForKey:QTTrackIDAttribute]]);
    CHECK([[video attributeForKey:QTTrackFormatSummaryAttribute] containsString:@"64"]);
    CHECK([[video attributeForKey:QTTrackDisplayNameAttribute] length] > 0);
    CHECK(NSEqualSizes([[video attributeForKey:QTTrackDimensionsAttribute] sizeValue], NSMakeSize(64, 48)));
    CHECK([video isEnabled]);
    video.enabled = NO;
    CHECK(![video isEnabled] && ![[video attributeForKey:QTTrackEnabledAttribute] boolValue]);
    CHECK(tintOf([movie frameImageAtTime:at(300)]) != 'r');
    video.enabled = YES;
    CHECK(tintOf([movie frameImageAtTime:at(300)]) == 'r');
    added.volume = 0.5;
    CHECK(near(added.volume, 0.5, 0.01) && near([[added attributeForKey:QTTrackVolumeAttribute] floatValue], 0.5, 0.01));

    video.trackAttributes = @{QTTrackDisplayNameAttribute: @"Pictures", QTTrackLayerAttribute: @(-3), QTTrackUsageInPosterAttribute: @NO,
                              QTTrackBoundsAttribute: [NSValue valueWithRect:NSMakeRect(10, 20, 128, 96)]};
    NSDictionary *read = video.trackAttributes;
    CHECK([read[QTTrackDisplayNameAttribute] isEqual:@"Pictures"] && [read[QTTrackLayerAttribute] shortValue] == -3);
    CHECK(![read[QTTrackUsageInPosterAttribute] boolValue] && [read[QTTrackUsageInMovieAttribute] boolValue]);
    CHECK(NSEqualRects([read[QTTrackBoundsAttribute] rectValue], NSMakeRect(10, 20, 128, 96)));

    [movie generateApertureModeDimensions];
    CHECK([[video attributeForKey:QTTrackHasApertureModeDimensionsAttribute] boolValue] && [[movie attributeForKey:QTMovieHasApertureModeDimensionsAttribute] boolValue]);
    CHECK(NSEqualSizes([video apertureModeDimensionsForMode:QTMovieApertureModeEncodedPixels], NSMakeSize(64, 48)));
    [video setApertureModeDimensions:NSMakeSize(60, 44) forMode:QTMovieApertureModeClean];
    CHECK(NSEqualSizes([video apertureModeDimensionsForMode:QTMovieApertureModeClean], NSMakeSize(60, 44)));
    [movie removeApertureModeDimensions];
    CHECK(![[video attributeForKey:QTTrackHasApertureModeDimensionsAttribute] boolValue]);

    QTMedia *media = video.media;
    CHECK(media && media == video.media && media.track == video);
    CHECK([media hasCharacteristic:QTMediaCharacteristicVisual] && [media hasCharacteristic:QTMediaCharacteristicCanStep]);
    CHECK(![media hasCharacteristic:QTMediaCharacteristicAudio] && ![media hasCharacteristic:QTMediaCharacteristicHasSkinData]);
    CHECK([[media attributeForKey:QTMediaTypeAttribute] isEqual:QTMediaTypeVideo]);
    CHECK([[media attributeForKey:QTMediaSampleCountAttribute] longValue] == 3);
    CHECK(units([[media attributeForKey:QTMediaDurationAttribute] QTTimeValue]) == 1800);
    CHECK([[media attributeForKey:QTMediaTimeScaleAttribute] longValue] > 0);
    [media setAttribute:@7 forKey:QTMediaQualityAttribute];
    media.mediaAttributes = @{QTMediaModificationTimeAttribute: [NSDate dateWithTimeIntervalSince1970:1000000000]};
    CHECK([media.mediaAttributes[QTMediaQualityAttribute] shortValue] == 7);
    CHECK([media.mediaAttributes[QTMediaModificationTimeAttribute] timeIntervalSince1970] == 1000000000);

    [movie removeTrack:added];
    CHECK(movie.tracks.count == 1 && added.movie == nil);

    // A track's own edits leave the others alone.
    [video deleteSegment:from(0, 600)];
    CHECK(length(movie) == 1200 && tintOf([movie frameImageAtTime:at(300)]) == 'g');
    [video insertEmptySegmentAt:from(0, 300)];
    CHECK(length(movie) == 1500);
    [video scaleSegment:from(300, 600) newDuration:at(300)];
    CHECK(length(movie) == 1200);
    // A track doesn't keep its movie, so that has to be kept.
    QTMovie *other = colors();
    QTTrack *source = [other tracksOfMediaType:QTMediaTypeVideo][0];
    [video insertSegmentOfTrack:source timeRange:from(0, 600) atTime:at(0)];
    CHECK(length(movie) == 1800);
    [video insertSegmentOfTrack:source fromRange:from(1200, 600) scaledToRange:from(0, 300)];
    [video addImage:plain(NSColor.redColor, 64, 48) forDuration:at(60) withAttributes:@{QTAddImageCodecType: @"jpeg"}];
    CHECK(length(movie) >= 1860);
}

static void testEditing(void) {
    QTMovie *movie = colors();
    NSArray *names = posted(movie, ^{ [movie deleteSegment:from(600, 600)]; });
    CHECK([names containsObject:QTMovieEditedNotification]);
    CHECK(length(movie) == 1200);
    CHECK(tintOf([movie frameImageAtTime:at(300)]) == 'r' && tintOf([movie frameImageAtTime:at(900)]) == 'b');

    [movie insertSegmentOfMovie:colors() timeRange:from(600, 600) atTime:at(600)];
    CHECK(length(movie) == 1800 && tintOf([movie frameImageAtTime:at(900)]) == 'g' && tintOf([movie frameImageAtTime:at(1500)]) == 'b');
    [movie insertEmptySegmentAt:from(0, 600)];
    CHECK(length(movie) == 2400 && tintOf([movie frameImageAtTime:at(900)]) == 'r');
    [movie scaleSegment:from(600, 600) newDuration:at(1200)];
    CHECK(length(movie) == 3000 && tintOf([movie frameImageAtTime:at(1700)]) == 'r' && tintOf([movie frameImageAtTime:at(1900)]) == 'g');

    // Selections of movies: all of the other movie stands for an empty one there.
    movie = colors();
    QTMovie *other = colors();
    movie.selection = from(600, 600);
    other.selection = from(1200, 600);
    [movie replaceSelectionWithSelectionFromMovie:other];
    CHECK(length(movie) == 1800 && tintOf([movie frameImageAtTime:at(900)]) == 'b');
    [movie appendSelectionFromMovie:other];
    CHECK(length(movie) == 2400 && tintOf([movie frameImageAtTime:at(2100)]) == 'b');
    other.selection = from(0, 0);
    [movie appendSelectionFromMovie:other];
    CHECK(length(movie) == 4200);

    movie = colors();
    [movie insertSegmentOfMovie:[QTMovie movieWithData:tone() error:NULL] fromRange:from(0, 600) scaledToRange:from(0, 1800)];
    CHECK(length(movie) == 1800 && movie.tracks.count == 2);
    CHECK([movie trackByInsertingSegmentOfTrack:movie.tracks[0] timeRange:from(0, 600) atTime:at(0)] != nil);
    CHECK([movie trackByInsertingSegmentOfTrack:movie.tracks[0] fromRange:from(0, 600) scaledToRange:from(0, 300)] != nil);
    CHECK([movie insertSegmentOfTrack:movie.tracks[0] fromRange:from(0, 600) scaledToRange:from(0, 300)] != nil);
    CHECK(movie.tracks.count == 5);

    // A part of a movie is another, editable one.
    NSError *error = nil;
    QTMovie *part = [colors() movieWithTimeRange:from(300, 600) error:&error];
    CHECK(length(part) == 600 && [[part attributeForKey:QTMovieEditableAttribute] boolValue]);
    CHECK(tintOf([part frameImageAtTime:at(100)]) == 'r' && tintOf([part frameImageAtTime:at(500)]) == 'g');
    CHECK(length([[QTMovie alloc] initWithMovie:colors() timeRange:from(0, 60) error:&error]) == 60);
    [part invalidate];
    CHECK(part.tracks.count == 0);
}

static void testPlayback(void) {
    QTMovie *movie = colors();
    movie.volume = 0;
    __block float rate = -9;
    id token = [NSNotificationCenter.defaultCenter addObserverForName:QTMovieRateDidChangeNotification object:movie queue:nil usingBlock:^(NSNotification *note) {
        rate = [note.userInfo[QTMovieRateDidChangeNotificationParameter] floatValue];
    }];
    CHECK(movie.rate == 0 && movie.currentTime.timeValue == 0);
    [movie play];
    CHECK(movie.rate == 1 && rate == 1);
    CHECK(eventually(^{ return (BOOL)(units(movie.currentTime) >= 200); }));
    [movie stop];
    CHECK(movie.rate == 0 && rate == 0);
    long long stopped = units(movie.currentTime);
    [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
    CHECK(units(movie.currentTime) == stopped);

    // It ends by itself, at its end.
    NSArray *names = posted(movie, ^{
        movie.currentTime = at(1700);
        [movie play];
        CHECK(eventually(^{ return (BOOL)(movie.rate == 0); }));
    });
    CHECK([names containsObject:QTMovieTimeDidChangeNotification] && [names containsObject:QTMovieDidEndNotification]);
    CHECK(units(movie.currentTime) == 1800);

    // Looping, it goes on.
    [movie setAttribute:@YES forKey:QTMovieLoopsAttribute];
    movie.currentTime = at(1700);
    [movie play];
    CHECK(eventually(^{ return (BOOL)(units(movie.currentTime) < 1000); }));
    CHECK(movie.rate == 1);
    [movie stop];
    [movie setAttribute:@NO forKey:QTMovieLoopsAttribute];

    [movie gotoEnd];
    CHECK(units(movie.currentTime) == 1800);
    [movie gotoBeginning];
    CHECK(movie.currentTime.timeValue == 0);
    [movie stepForward];
    CHECK(units(movie.currentTime) == 600 && tintOf(movie.currentFrameImage) == 'g');
    [movie stepBackward];
    CHECK(units(movie.currentTime) == 0 && tintOf(movie.currentFrameImage) == 'r');
    [movie setAttribute:[NSValue valueWithQTTime:at(1300)] forKey:QTMoviePosterTimeAttribute];
    [movie gotoPosterTime];
    CHECK(units(movie.currentTime) == 1300);
    movie.selection = from(600, 300);
    [movie gotoBeginning];
    [movie gotoNextSelectionPoint];
    CHECK(units(movie.currentTime) == 600);
    [movie gotoNextSelectionPoint];
    CHECK(units(movie.currentTime) == 900);
    [movie gotoPreviousSelectionPoint];
    CHECK(units(movie.currentTime) == 600);

    names = posted(movie, ^{ movie.volume = 0.5; movie.muted = YES; });
    CHECK([names containsObject:QTMovieVolumeDidChangeNotification] && movie.muted && movie.volume == 0.5f);

    // A delegate that says it did the work keeps the movie from moving on, and so does not idling.
    Watcher *delegate = [Watcher new];
    delegate.takesOver = YES;
    movie.delegate = delegate;
    [movie play];
    CHECK(eventually(^{ return (BOOL)(delegate.tasks > 2); }));
    delegate.takesOver = NO;
    CHECK([movie isIdling]);
    movie.idling = NO;
    NSUInteger tasks = delegate.tasks;
    [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
    CHECK(delegate.tasks == tasks && ![movie isIdling]);
    movie.idling = YES;
    CHECK(eventually(^{ return (BOOL)(delegate.tasks > tasks); }));
    [movie stop];
    [NSNotificationCenter.defaultCenter removeObserver:token];

    // A movie moves from one thread to another.
    CHECK([movie attachToCurrentThread]);
    __block BOOL refused = NO, taken = NO;
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    [NSThread detachNewThreadWithBlock:^{ refused = ![movie attachToCurrentThread]; dispatch_semaphore_signal(done); }];
    dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
    CHECK([movie detachFromCurrentThread]);
    [NSThread detachNewThreadWithBlock:^{
        [QTMovie enterQTKitOnThread];
        taken = [movie attachToCurrentThread] && [movie detachFromCurrentThread];
        [QTMovie exitQTKitOnThread];
        dispatch_semaphore_signal(done);
    }];
    dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
    CHECK(refused && taken);

    // A movie that plays goes away when its program lets go of it.
    __weak QTMovie *gone = nil;
    @autoreleasepool {
        QTMovie *last = colors();
        last.volume = 0;
        [last play];
        [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
        CHECK([last.tracks[0] media] != nil);
        gone = last;
    }
    CHECK(gone == nil);
}

static void testImages(void) {
    QTMovie *movie = colors();
    NSError *error = nil;
    NSImage *image = (__bridge NSImage *)[movie frameImageAtTime:at(900) withAttributes:nil error:&error];
    CHECK([image isKindOfClass:NSImage.class] && NSEqualSizes(image.size, NSMakeSize(64, 48)) && tintOf(image) == 'g');
    CHECK([image.representations.firstObject isKindOfClass:NSBitmapImageRep.class]);

    NSValue *size = [NSValue valueWithSize:NSMakeSize(32, 24)];
    CGImageRef picture = [movie frameImageAtTime:at(900) withAttributes:@{QTMovieFrameImageType: QTMovieFrameImageTypeCGImageRef, QTMovieFrameImageSize: size} error:&error];
    CHECK(picture && CFGetTypeID(picture) == CGImageGetTypeID() && CGImageGetWidth(picture) == 32 && CGImageGetHeight(picture) == 24 && tint(picture) == 'g');
    CVPixelBufferRef buffer = [movie frameImageAtTime:at(1500) withAttributes:@{QTMovieFrameImageType: QTMovieFrameImageTypeCVPixelBufferRef} error:&error];
    CHECK(buffer && CFGetTypeID(buffer) == CVPixelBufferGetTypeID() && CVPixelBufferGetWidth(buffer) == 64);
    if (buffer) {
        CVPixelBufferLockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
        const uint8_t *bytes = CVPixelBufferGetBaseAddress(buffer);
        CHECK(bytes[0] > 180 && bytes[1] < 80 && bytes[2] < 80);
        CVPixelBufferUnlockBaseAddress(buffer, kCVPixelBufferLock_ReadOnly);
    }
    CIImage *filtered = (__bridge CIImage *)[movie frameImageAtTime:at(0) withAttributes:@{QTMovieFrameImageType: QTMovieFrameImageTypeCIImage} error:&error];
    CHECK([filtered isKindOfClass:CIImage.class] && filtered.extent.size.width == 64);

    // A texture, where the machine still has a renderer for one.
    CGLPixelFormatAttribute wanted[] = {kCGLPFAColorSize, 24, 0};
    CGLPixelFormatObj format = NULL;
    CGLContextObj context = NULL;
    GLint screens = 0;
    if (CGLChoosePixelFormat(wanted, &format, &screens) == kCGLNoError && format && CGLCreateContext(format, NULL, &context) == kCGLNoError) {
        CVOpenGLTextureRef texture = [movie frameImageAtTime:at(0) withAttributes:@{
            QTMovieFrameImageType: QTMovieFrameImageTypeCVOpenGLTextureRef, QTMovieFrameImageOpenGLContext: [NSValue valueWithPointer:context],
            QTMovieFrameImagePixelFormat: [NSValue valueWithPointer:format],
        } error:&error];
        CHECK(texture && CFGetTypeID(texture) == CVOpenGLTextureGetTypeID() && CVOpenGLTextureGetName(texture) != 0);
        CGLReleaseContext(context);
    } else {
        fprintf(stderr, "no OpenGL renderer, so no texture was tested\n");
    }
    if (format) CGLReleasePixelFormat(format);

    // It needs a context.
    error = nil;
    CHECK(![movie frameImageAtTime:at(0) withAttributes:@{QTMovieFrameImageType: QTMovieFrameImageTypeCVOpenGLTextureRef} error:&error] && error);
    error = nil;
    CHECK(![movie frameImageAtTime:at(0) withAttributes:@{QTMovieFrameImageType: @"no such type"} error:&error] && error);
    error = nil;
    CHECK(![[QTMovie movieWithData:tone() error:NULL] frameImageAtTime:at(0) withAttributes:nil error:&error] && error);
}

static void testChapters(void) {
    QTMovie *movie = colors();
    CHECK(!movie.hasChapters && movie.chapterCount == 0 && [movie removeChapters]);
    NSError *error = nil;
    NSArray *chapters = @[
        @{QTMovieChapterName: @"Red", QTMovieChapterStartTime: [NSValue valueWithQTTime:at(0)]},
        @{QTMovieChapterName: @"Blue, or \u84DD", QTMovieChapterStartTime: [NSValue valueWithQTTime:at(1200)]},
    ];
    NSArray *names = posted(movie, ^{ [movie addChapters:chapters withAttributes:nil error:NULL]; });
    CHECK([names containsObject:QTMovieChapterListDidChangeNotification]);
    CHECK([movie writeToFile:file(@"chapters.mov") withAttributes:nil]);
    QTMovie *opened = [QTMovie movieWithFile:file(@"chapters.mov") error:NULL];
    for (QTMovie *each in @[movie, opened ?: NSNull.null]) {
        if (![each isKindOfClass:QTMovie.class]) { CHECK(!"opened"); continue; }
        CHECK(each.hasChapters && each.chapterCount == 2);
        CHECK([each.chapters[1][QTMovieChapterName] isEqual:chapters[1][QTMovieChapterName]]);
        CHECK(units([each.chapters[1][QTMovieChapterStartTime] QTTimeValue]) == 1200 && units([each startTimeOfChapter:1]) == 1200);
        CHECK([each chapterIndexForTime:at(1199)] == 0 && [each chapterIndexForTime:at(1200)] == 1);
    }
    RAISES(QTMovieUneditableException, [opened removeChapters]);
    RAISES(QTMovieUneditableException, [opened addChapters:chapters withAttributes:nil error:NULL]);
    [movie addChapters:@[@{QTMovieChapterName: @"No time"}] withAttributes:nil error:&error];
    CHECK(error && movie.chapterCount == 2);
    CHECK([movie removeChapters] && !movie.hasChapters);
}

static void testMetadata(void) {
    QTMovie *movie = colors();
    [movie setAttribute:@"Colors" forKey:QTMovieDisplayNameAttribute];
    [movie setAttribute:@"Nobody" forKey:QTMovieCopyrightAttribute];
    CHECK([movie writeToFile:file(@"metadata.mov") withAttributes:nil]);
    movie = [QTMovie movieWithFile:file(@"metadata.mov") error:NULL];
    CHECK([[movie attributeForKey:QTMovieCopyrightAttribute] isEqual:@"Nobody"]);
    NSMutableDictionary *common = [NSMutableDictionary dictionary];
    for (QTMetadataItem *item in movie.commonMetadata) common[item.key] = item.stringValue;
    CHECK([common[QTMetadataCommonKeyTitle] isEqual:@"Colors"] && [common[QTMetadataCommonKeyCopyrights] isEqual:@"Nobody"]);
    CHECK(movie.availableMetadataFormats.count > 0);
    for (NSString *format in movie.availableMetadataFormats) CHECK([movie metadataForFormat:format].count > 0);
    CHECK([movie metadataForFormat:@"no such format"].count == 0);
    CHECK([movie.tracks[0] commonMetadata] && [movie.tracks[0] availableMetadataFormats] && [movie.tracks[0] metadataForFormat:@"none"]);
}

static NSNumber *type(const char *code) { return @((long)NSSwapBigIntToHost(*(const uint32_t *)code)); }

static void testWriting(void) {
    QTMovie *movie = colors();
    [movie insertSegmentOfTrack:[[QTMovie movieWithData:tone() error:NULL] tracks][0] timeRange:from(0, 600) atTime:at(0)];
    NSData *bytes = movie.movieFormatRepresentation;
    CHECK(bytes && length([QTMovie movieWithData:bytes error:NULL]) == 1800);

    // A movie, then others by the type of file.
    struct { const char *type, *name; NSUInteger tracks; } kinds[] = {{"MooV", "kind.mov", 2}, {"mpg4", "kind.mp4", 2}, {"WAVE", "kind.wav", 1}};
    for (int i = 0; i < 3; i++) {
        NSError *error = nil;
        NSString *path = file(@(kinds[i].name));
        CHECK([movie writeToFile:path withAttributes:@{QTMovieExport: @YES, QTMovieExportType: type(kinds[i].type)} error:&error]);
        CHECK([[QTMovie movieWithFile:path error:NULL] tracks].count == kinds[i].tracks);
    }

    Watcher *delegate = [Watcher new];
    movie.delegate = delegate;
    CHECK([movie writeToFile:file(@"watched.mov") withAttributes:nil]);
    CHECK([delegate.phases.firstObject intValue] == QTMovieOperationBeginPhase && [delegate.phases.lastObject intValue] == QTMovieOperationEndPhase);
    CHECK([delegate.phases containsObject:@(QTMovieOperationUpdatePercentPhase)]);
    delegate.refuses = YES;
    NSError *error = nil;
    CHECK(![movie writeToFile:file(@"refused.mov") withAttributes:nil error:&error] && error.code == userCanceledErr);
    CHECK(![NSFileManager.defaultManager fileExistsAtPath:file(@"refused.mov")]);
    movie.delegate = nil;

    error = nil;
    CHECK(![movie writeToFile:file(@"unknown") withAttributes:@{QTMovieExport: @YES, QTMovieExportType: type("nope")} error:&error] && error);
    error = nil;
    CHECK(![movie writeToFile:file(@"no/such/folder.mov") withAttributes:nil error:&error] && error);

    // Movies that are saved where they are.
    error = nil;
    NSString *path = file(@"writable.mov");
    QTMovie *writable = [[QTMovie alloc] initToWritableFile:path error:&error];
    CHECK(writable && [[writable attributeForKey:QTMovieEditableAttribute] boolValue] && [NSFileManager.defaultManager fileExistsAtPath:path]);
    [writable addImage:plain(NSColor.redColor, 64, 48) forDuration:at(600) withAttributes:@{QTAddImageCodecType: @"jpeg"}];
    CHECK(writable.canUpdateMovieFile && writable.updateMovieFile);
    QTMovie *opened = [QTMovie movieWithAttributes:@{QTMovieFileNameAttribute: path, QTMovieEditableAttribute: @YES} error:&error];
    CHECK(length(opened) == 600 && opened.canUpdateMovieFile);
    [opened scaleSegment:from(0, 600) newDuration:at(300)];
    CHECK(opened.updateMovieFile && length([QTMovie movieWithFile:path error:NULL]) == 300);
    CHECK(tintOf([opened frameImageAtTime:at(0)]) == 'r');
    [NSFileManager.defaultManager setAttributes:@{NSFilePosixPermissions: @0444} ofItemAtPath:path error:NULL];
    CHECK(!opened.canUpdateMovieFile && !opened.updateMovieFile);
    CHECK(![[QTMovie movieWithData:bytes error:NULL] canUpdateMovieFile]);

    NSMutableData *memory = [NSMutableData data];
    writable = [[QTMovie alloc] initToWritableData:memory error:&error];
    [writable addImage:plain(NSColor.blueColor, 64, 48) forDuration:at(600) withAttributes:nil];
    CHECK(writable.updateMovieFile && length([QTMovie movieWithData:memory error:NULL]) == 600);
    writable = [[QTMovie alloc] initToWritableDataReference:[QTDataReference dataReferenceWithReferenceToFile:file(@"reference.mov")] error:&error];
    CHECK(writable && [NSFileManager.defaultManager fileExistsAtPath:file(@"reference.mov")]);
    error = nil;
    CHECK(![[QTMovie alloc] initToWritableFile:file(@"no/such/folder.mov") error:&error] && error);
}

int main(void) {
    @autoreleasepool {
        folder = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
        [NSFileManager.defaultManager createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:NULL];
        void (*tests[])(void) = {testOpening, testAttributes, testTracks, testEditing, testPlayback, testImages, testChapters, testMetadata, testWriting};
        for (size_t i = 0; i < sizeof(tests) / sizeof(*tests); i++) @autoreleasepool { tests[i](); }
        [NSFileManager.defaultManager removeItemAtPath:folder error:NULL];
    }
    if (failures) { fprintf(stderr, "%d failed\n", failures); return 1; }
    puts("QTKit's movies behave as documented");
    return 0;
}
