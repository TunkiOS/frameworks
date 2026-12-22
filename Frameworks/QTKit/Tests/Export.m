// Tests export sessions, export and compression options, and the modernizer through the
// Objective-C interface. The media is made here, with the framework itself or byte by byte.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

static int failures;
#define CHECK(...) do { @autoreleasepool { if (!(__VA_ARGS__)) { fprintf(stderr, "%s:%d: failed: %s\n", __FILE_NAME__, __LINE__, #__VA_ARGS__); failures++; } } } while (0)

static NSString *folder;
static NSURL *place(NSString *name) { return [NSURL fileURLWithPath:[folder stringByAppendingPathComponent:name]]; }
static NSArray *files(void) {
    return [[NSFileManager.defaultManager contentsOfDirectoryAtPath:folder error:NULL] sortedArrayUsingSelector:@selector(compare:)];
}
static void clear(void) {
    for (NSString *name in files()) [NSFileManager.defaultManager removeItemAtURL:place(name) error:NULL];
}

/// Runs the run loop until something is true, for at most thirty seconds.
static BOOL eventually(BOOL (^condition)(void)) {
    NSDate *end = [NSDate dateWithTimeIntervalSinceNow:30];
    while (!condition()) {
        if (end.timeIntervalSinceNow < 0) return NO;
        [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.01]];
    }
    return YES;
}

static double seconds(QTTime time) { return (double)time.timeValue / time.timeScale; }

/// A WAV file of so many seconds of stereo sound at 44.1 kHz.
static NSData *sound(int length) {
    uint32_t bytes = 44100 * 4 * length, rest = bytes + 36, sixteen = 16, rate = 44100, perSecond = 44100 * 4;
    uint16_t form[2] = { 1, 2 }, frame[2] = { 4, 16 };
    NSMutableData *data = [NSMutableData dataWithBytes:"RIFF" length:4];
    [data appendBytes:&rest length:4];
    [data appendBytes:"WAVEfmt " length:8];
    [data appendBytes:&sixteen length:4];
    [data appendBytes:form length:4];
    [data appendBytes:&rate length:4];
    [data appendBytes:&perSecond length:4];
    [data appendBytes:frame length:4];
    [data appendBytes:"data" length:4];
    [data appendBytes:&bytes length:4];
    for (int index = 0; index < 44100 * length; index++) {
        int16_t value = (int16_t)(9000 * sin(index * 2 * M_PI * 440 / 44100)), both[2] = { value, value };
        [data appendBytes:both length:4];
    }
    return data;
}

/// Red and then blue for a second each, with sound under them if asked for.
static QTMovie *encoded(NSString *codec, CGFloat width, CGFloat height, BOOL hasSound) {
    QTMovie *movie = [[QTMovie alloc] initToWritableData:[NSMutableData data] error:NULL];
    [movie setAttribute:@YES forKey:QTMovieEditableAttribute];
    for (NSColor *color in @[ NSColor.redColor, NSColor.blueColor ]) {
        NSImage *image = [NSImage imageWithSize:NSMakeSize(width, height) flipped:NO drawingHandler:^BOOL(NSRect box) {
            [color set];
            NSRectFill(box);
            return YES;
        }];
        [movie addImage:image forDuration:QTMakeTime(600, 600) withAttributes:@{ QTAddImageCodecType: codec }];
    }
    if (hasSound) {
        QTMovie *added = [[QTMovie alloc] initWithDataReference:[QTDataReference dataReferenceWithReferenceToData:sound(2) name:@"a.wav" MIMEType:nil] error:NULL];
        QTTimeRange all = QTMakeTimeRange(QTZeroTime, added.duration);
        [movie insertSegmentOfMovie:added fromRange:all scaledToRange:all];
    }
    return movie;
}
static QTMovie *sample(CGFloat width, CGFloat height, BOOL hasSound) { return encoded(@"jpeg", width, height, hasSound); }

/// Whether the middle of a movie's picture at a time has most of a color's part.
static BOOL shows(QTMovie *movie, double time, int channel) {
    NSImage *image = [movie frameImageAtTime:QTMakeTimeWithTimeInterval(time)];
    NSBitmapImageRep *bitmap = [NSBitmapImageRep imageRepWithData:image.TIFFRepresentation];
    NSColor *color = [[bitmap colorAtX:bitmap.pixelsWide / 2 y:bitmap.pixelsHigh / 2] colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    CGFloat parts[] = { color.redComponent, color.greenComponent, color.blueComponent };
    return color && parts[channel] > 0.6 && parts[(channel + 1) % 3] < 0.4 && parts[(channel + 2) % 3] < 0.4;
}

@interface Listener : NSObject <QTExportSessionDelegate>
@property NSMutableArray<NSString *> *told;
@property NSMutableArray<NSNumber *> *progress;
@property NSError *error;
@property BOOL cancels, wasElsewhere;
@end
@implementation Listener
- (instancetype)init {
    if ((self = [super init])) (void)(_told = [NSMutableArray array]), _progress = [NSMutableArray array];
    return self;
}
- (void)note:(NSString *)what {
    [_told addObject:what];
    _wasElsewhere |= !NSThread.isMainThread;
}
- (void)exportSessionDidSucceed:(QTExportSession *)session { [self note:session.isFinished ? @"succeeded" : @"early"]; }
- (void)exportSession:(QTExportSession *)session didFailWithError:(NSError *)error { _error = error; [self note:@"failed"]; }
- (void)exportSessionWasCancelled:(QTExportSession *)session { [self note:session.isCancelled ? @"cancelled" : @"early"]; }
- (void)exportSession:(QTExportSession *)session didReachProgress:(double)progress {
    if (!_progress.count) [self note:@"progress"];
    [_progress addObject:@(progress)];
    _wasElsewhere |= !NSThread.isMainThread;
    if (_cancels) [session cancel];
}
- (BOOL)isOver { return [@[ @"succeeded", @"failed", @"cancelled", @"early" ] containsObject:_told.lastObject]; }
@end

static QTExportSession *session(QTMovie *movie, NSString *identifier, NSString *name) {
    NSError *error = nil;
    QTExportSession *made = [[QTExportSession alloc] initWithMovie:movie exportOptions:[QTExportOptions exportOptionsWithIdentifier:identifier] outputURL:place(name) error:&error];
    if (!made) fprintf(stderr, "%s: %s\n", identifier.UTF8String, error.description.UTF8String);
    return made;
}

static void checkOptions(void) {
    NSArray *all = @[
        QTExportOptionsAppleM4VCellular, QTExportOptionsAppleM4V480pSD, QTExportOptionsAppleM4ViPod, QTExportOptionsAppleM4VAppleTV, QTExportOptionsAppleM4VWiFi,
        QTExportOptionsAppleM4V720pHD, QTExportOptionsQuickTimeMovie480p, QTExportOptionsQuickTimeMovie720p, QTExportOptionsQuickTimeMovie1080p, QTExportOptionsAppleM4A,
    ];
    CHECK([[QTExportOptions allExportOptionsIdentifiers] isEqual:all]);
    NSMutableSet *names = [NSMutableSet set];
    for (NSString *identifier in all) {
        QTExportOptions *options = [QTExportOptions exportOptionsWithIdentifier:identifier];
        CHECK([options isKindOfClass:QTExportOptions.class] && [options copy] == options && options.localizedExportOptionsSummary.length > 0);
        NSString *type = [identifier isEqual:QTExportOptionsAppleM4A] ? @"com.apple.m4a-audio" : [identifier containsString:@"QuickTimeMovie"] ? @"com.apple.quicktime-movie" : @"com.apple.m4v-video";
        CHECK([options.recommendedFileTypesForExportedFile isEqual:@[ type ]]);
        [names addObject:[QTExportOptions localizedNameForExportOptionsIdentifier:identifier]];
    }
    CHECK(names.count == all.count);
    CHECK([QTExportOptions exportOptionsWithIdentifier:@"none"] == nil && [QTExportOptions localizedNameForExportOptionsIdentifier:@"none"] == nil);
    CHECK([[QTExportOptions exportOptionsIdentifiersCompatibleWithMovie:sample(64, 48, YES)] isEqual:all]);
    CHECK([[QTExportOptions exportOptionsIdentifiersCompatibleWithMovie:sample(64, 48, NO)] isEqual:[all subarrayWithRange:NSMakeRange(0, 9)]]);
    CHECK([QTExportOptions exportOptionsIdentifiersCompatibleWithMovie:[QTMovie movie]].count == 0);

    NSArray *video = [QTCompressionOptions compressionOptionsIdentifiersForMediaType:QTMediaTypeVideo];
    CHECK([video containsObject:@"QTCompressionOptions240SizeH264Video"] && ![video containsObject:@"QTCompressionOptions240SizeMPEG4Video"]);
    CHECK([QTCompressionOptions compressionOptionsIdentifiersForMediaType:QTMediaTypeText].count == 0);
    for (NSString *type in @[ QTMediaTypeVideo, QTMediaTypeSound ]) {
        for (NSString *identifier in [QTCompressionOptions compressionOptionsIdentifiersForMediaType:type]) {
            QTCompressionOptions *options = [QTCompressionOptions compressionOptionsWithIdentifier:identifier];
            CHECK([options.mediaType isEqual:type] && options.localizedDisplayName.length > 0 && options.localizedCompressionOptionsSummary.length > 0);
            CHECK([options isEqualToCompressionOptions:[QTCompressionOptions compressionOptionsWithIdentifier:identifier]]);
            CHECK([identifier isEqual:video[0]] || ![options isEqualToCompressionOptions:[QTCompressionOptions compressionOptionsWithIdentifier:video[0]]]);
        }
    }
    CHECK([QTCompressionOptions compressionOptionsWithIdentifier:@"none"] == nil);
}

/// Every way to export, each file opened again.
static void checkEachExport(void) {
    QTMovie *movie = sample(800, 600, YES);
    NSData *before = movie.movieFormatRepresentation;
    NSDictionary *widths = @{
        QTExportOptionsAppleM4VCellular: @400, QTExportOptionsAppleM4V480pSD: @640, QTExportOptionsAppleM4ViPod: @640, QTExportOptionsAppleM4VAppleTV: @720,
        QTExportOptionsAppleM4VWiFi: @480, QTExportOptionsAppleM4V720pHD: @800, QTExportOptionsQuickTimeMovie480p: @640, QTExportOptionsQuickTimeMovie720p: @800,
        QTExportOptionsQuickTimeMovie1080p: @800,
    };
    for (NSString *identifier in [QTExportOptions allExportOptionsIdentifiers]) {
        @autoreleasepool {
            QTExportSession *export = session(movie, identifier, [identifier stringByAppendingString:@".mov"]);
            CHECK(export.localizedExportSessionOutputSummary.length > 0 && !export.isRunning && !export.isFinished && export.progress == 0);
            [export run];
            NSError *error = nil;
            CHECK([export waitUntilFinished:&error] && error == nil && export.isFinished && !export.isRunning && !export.isCancelled && export.progress == 1);
            QTMovie *made = [QTMovie movieWithURL:place([identifier stringByAppendingString:@".mov"]) error:NULL];
            double width = [widths[identifier] doubleValue];
            CHECK(fabs(seconds(made.duration) - 2) < 0.1);
            CHECK([made tracksOfMediaType:QTMediaTypeSound].count == 1 && [made tracksOfMediaType:QTMediaTypeVideo].count == (width > 0));
            if (width > 0) {
                CHECK(NSEqualSizes([[made attributeForKey:QTMovieNaturalSizeAttribute] sizeValue], NSMakeSize(width, width * 3 / 4)));
                CHECK([export.localizedExportSessionOutputSummary containsString:[NSString stringWithFormat:@"%g", width]]);
                CHECK(shows(made, 0.5, 0) && shows(made, 1.5, 2));
            }
        }
    }
    CHECK(files().count == 10 && [movie.movieFormatRepresentation length] == before.length && seconds(movie.duration) == 2);
    clear();
}

static void checkDelegate(void) {
    QTMovie *movie = sample(64, 48, YES);
    Listener *listener = [Listener new];
    __weak QTExportSession *kept;
    @autoreleasepool {
        QTExportSession *export = session(movie, QTExportOptionsAppleM4ViPod, @"a.m4v");
        kept = export;
        export.delegate = listener;
        CHECK(export.delegate == listener && [export.exportOptions isKindOfClass:QTExportOptions.class]);
        [export run];
        [export run];
        // The movie goes on being edited, which the file doesn't have.
        [movie deleteSegment:QTMakeTimeRange(QTZeroTime, QTMakeTime(1, 1))];
    }
    // Nothing but the export itself keeps the session now.
    CHECK(eventually(^{ return listener.isOver; }));
    CHECK([listener.told isEqual:@[ @"progress", @"succeeded" ]] && !listener.wasElsewhere);
    CHECK([listener.progress isEqual:[listener.progress sortedArrayUsingSelector:@selector(compare:)]] && listener.progress.lastObject.doubleValue == 1 && listener.progress.count > 2);
    CHECK(eventually(^BOOL { return kept == nil; }));
    QTMovie *made = [QTMovie movieWithURL:place(@"a.m4v") error:NULL];
    CHECK(fabs(seconds(made.duration) - 2) < 0.1);
    CHECK([files() isEqual:@[ @"a.m4v" ]]);
    clear();
}

static void checkCancelling(void) {
    QTMovie *movie = sample(64, 48, YES);
    // Before.
    Listener *listener = [Listener new];
    QTExportSession *export = session(movie, QTExportOptionsAppleM4ViPod, @"a.m4v");
    export.delegate = listener;
    [export cancel];
    [export run];
    NSError *error = nil;
    CHECK(![export waitUntilFinished:&error] && error.code == -128 && export.isCancelled && export.isFinished && !export.isRunning);
    CHECK(eventually(^{ return listener.isOver; }) && [listener.told isEqual:@[ @"cancelled" ]]);
    CHECK(files().count == 0);
    // During, with enough to do that it isn't over first.
    QTMovie *large = sample(1920, 1080, YES);
    [large insertSegmentOfMovie:large timeRange:QTMakeTimeRange(QTZeroTime, large.duration) atTime:large.duration];
    export = session(large, QTExportOptionsQuickTimeMovie1080p, @"b.mov");
    listener = [Listener new];
    export.delegate = listener;
    [export run];
    CHECK(export.isRunning && !export.isFinished);
    [export cancel];
    CHECK(export.isCancelled);
    error = nil;
    CHECK(![export waitUntilFinished:&error] && [error.domain isEqual:NSOSStatusErrorDomain] && error.code == -128 && export.isFinished);
    CHECK(eventually(^{ return listener.isOver; }) && [listener.told.lastObject isEqual:@"cancelled"] && !listener.wasElsewhere);
    CHECK(files().count == 0);
    // After.
    export = session(movie, QTExportOptionsAppleM4A, @"c.m4a");
    listener = [Listener new];
    listener.cancels = YES;
    [export run];
    CHECK([export waitUntilFinished:NULL]);
    export.delegate = listener;
    [export cancel];
    CHECK(eventually(^{ return listener.isOver; }) && [listener.told.lastObject isEqual:@"succeeded"] && !export.isCancelled);
    CHECK([files() isEqual:@[ @"c.m4a" ]]);
    clear();
}

static void checkErrors(void) {
    QTMovie *movie = sample(64, 48, NO);
    NSInteger (^code)(QTMovie *, NSString *, NSURL *) = ^(QTMovie *from, NSString *identifier, NSURL *url) {
        NSError *error = nil;
        QTExportSession *export = [[QTExportSession alloc] initWithMovie:from exportOptions:[QTExportOptions exportOptionsWithIdentifier:identifier] outputURL:url error:&error];
        return export ? 0 : error.localizedDescription.length ? error.code : 1;
    };
    CHECK(code(movie, QTExportOptionsAppleM4ViPod, [NSURL URLWithString:@"http://example.com/a.m4v"]) == -61);
    CHECK(code(movie, QTExportOptionsAppleM4ViPod, [NSURL fileURLWithPath:@"/nowhere/a.m4v"]) == -61);
    CHECK(code(movie, QTExportOptionsAppleM4A, place(@"a.m4a")) == -2004 && code([QTMovie movie], QTExportOptionsAppleM4ViPod, place(@"a.m4v")) == -2004);
    [[@"mine" dataUsingEncoding:NSUTF8StringEncoding] writeToURL:place(@"a.m4v") atomically:NO];
    CHECK(code(movie, QTExportOptionsAppleM4ViPod, place(@"a.m4v")) == -48);
    CHECK([[NSData dataWithContentsOfURL:place(@"a.m4v")] length] == 4);
    CHECK([[QTExportSession alloc] initWithMovie:movie exportOptions:[QTExportOptions exportOptionsWithIdentifier:QTExportOptionsAppleM4A] outputURL:place(@"b") error:NULL] == nil);

    // A file that comes there after the session was made.
    QTExportSession *export = session(movie, QTExportOptionsAppleM4ViPod, @"b.m4v");
    Listener *listener = [Listener new];
    export.delegate = listener;
    NSError *error = nil;
    CHECK(![export waitUntilFinished:&error] && error != nil && !export.isFinished);
    [NSData.data writeToURL:place(@"b.m4v") atomically:NO];
    [export run];
    CHECK(![export waitUntilFinished:&error] && error.code == -48 && export.isFinished && !export.isCancelled);
    CHECK(eventually(^{ return listener.isOver; }) && [listener.told.lastObject isEqual:@"failed"] && listener.error.code == -48);
    CHECK([files() isEqual:@[ @"a.m4v", @"b.m4v" ]]);
    clear();
}

/// Modernizes a file and waits, and gives the statuses there were after that it was asked to.
static QTMovieModernizer *modernize(NSURL *source, NSURL *destination, NSString *format, BOOL cancels) {
    QTMovieModernizer *modernizer = [[QTMovieModernizer alloc] initWithSourceURL:source destinationURL:destination];
    CHECK([modernizer.outputFormat isEqual:QTMovieModernizerOutputFormat_H264] && modernizer.status == QTMovieModernizerStatusUnknown && modernizer.error == nil);
    CHECK([modernizer.sourceURL isEqual:source] && [modernizer.destinationURL isEqual:destination]);
    if (format) modernizer.outputFormat = format;
    if (cancels) [modernizer cancel];
    dispatch_semaphore_t over = dispatch_semaphore_create(0);
    [modernizer modernizeWithCompletionHandler:^{ dispatch_semaphore_signal(over); }];
    // The main thread may wait, as this isn't called there.
    CHECK(dispatch_semaphore_wait(over, dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_SEC)) == 0);
    return modernizer;
}

static void checkModernizer(void) {
    QTMovie *movie = sample(64, 48, YES);
    NSURL *modern = place(@"a.mov"), *old = place(@"b.avi"), *made = place(@"c.mov"), *text = place(@"d.mov"), *none = place(@"none.mov");
    CHECK([movie writeToFile:modern.path withAttributes:nil]);
    // MPEG-4 video in an AVI file, which AV Foundation opens and doesn't play.
    CHECK([encoded(@"mp4v", 64, 48, YES) writeToFile:old.path withAttributes:@{ QTMovieExport: @YES, QTMovieExportType: @((UInt32)'VfW ') }]);
    [[@"text" dataUsingEncoding:NSUTF8StringEncoding] writeToURL:text atomically:NO];
    NSArray *before = files();
    NSData *bytes = [NSData dataWithContentsOfURL:old];

    NSError *error = nil;
    CHECK(![QTMovieModernizer requiresModernization:modern error:&error] && error == nil);
    CHECK([QTMovieModernizer requiresModernization:old error:&error] && error == nil);
    CHECK(![QTMovieModernizer requiresModernization:text error:&error] && error.code == -2048);
    error = nil;
    CHECK(![QTMovieModernizer requiresModernization:none error:&error] && error.code == -43 && ![QTMovieModernizer requiresModernization:none error:NULL]);
    CHECK([[QTMovieModernizer alloc] initWithSourceURL:[NSURL URLWithString:@"http://example.com/a.mov"] destinationURL:made] == nil);
    CHECK([[QTMovieModernizer alloc] initWithSourceURL:old destinationURL:[NSURL URLWithString:@"http://example.com/a.mov"]] == nil);

    QTMovieModernizer *modernizer = modernize(modern, made, nil, NO);
    CHECK(modernizer.status == QTMovieModernizerStatusNotRequired && modernizer.error == nil && [files() isEqual:before]);
    modernizer = modernize(old, made, nil, YES);
    CHECK(modernizer.status == QTMovieModernizerStatusCancelled && modernizer.error == nil && [files() isEqual:before]);
    modernizer = modernize(none, made, nil, NO);
    CHECK(modernizer.status == QTMovieModernizerStatusFailed && modernizer.error.code == -43);
    modernizer = modernize(old, made, @"another", NO);
    CHECK(modernizer.status == QTMovieModernizerStatusFailed && modernizer.error.code == -2004);
    modernizer = modernize(old, modern, nil, NO);
    CHECK(modernizer.status == QTMovieModernizerStatusFailed && modernizer.error.code == -48 && [files() isEqual:before]);

    for (NSString *format in @[ QTMovieModernizerOutputFormat_H264, QTMovieModernizerOutputFormat_AppleProRes422, QTMovieModernizerOutputFormat_AppleProRes4444 ]) {
        modernizer = modernize(old, made, format, NO);
        // It is over, so another handler is called at once, and nothing is done again.
        __block BOOL isCalled = NO;
        [modernizer modernizeWithCompletionHandler:^{ isCalled = YES; }];
        CHECK(isCalled && modernizer.status == QTMovieModernizerStatusCompletedWithSuccess && modernizer.error == nil);
        [modernizer modernizeWithCompletionHandler:nil];
        [modernizer cancel];
        CHECK(modernizer.status == QTMovieModernizerStatusCompletedWithSuccess);
        QTMovie *converted = [QTMovie movieWithURL:made error:NULL];
        // Both codecs play, in a file that does, so neither had to be converted. AVI files don't
        // say how long the last picture is shown, so it is there for one frame, at a second.
        CHECK(converted.tracks.count == 2 && fabs(seconds(converted.duration) - 2) < 0.1 && shows(converted, 0.5, 0) && shows(converted, 1, 2));
        CHECK(![QTMovieModernizer requiresModernization:made error:NULL]);
        [NSFileManager.defaultManager removeItemAtURL:made error:NULL];
    }
    CHECK([files() isEqual:before] && [[NSData dataWithContentsOfURL:old] isEqual:bytes]);
    modernizer.status = QTMovieModernizerStatusUnknown;
    CHECK(modernizer.status == QTMovieModernizerStatusUnknown);
    clear();
}

int main(void) {
    @autoreleasepool {
        folder = [NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString];
        [NSFileManager.defaultManager createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:NULL];
        checkOptions();
        checkEachExport();
        checkDelegate();
        checkCancelling();
        checkErrors();
        checkModernizer();
        [NSFileManager.defaultManager removeItemAtPath:folder error:NULL];
    }
    if (failures == 0) puts("QTKit export: all checks passed");
    return failures == 0 ? 0 : 1;
}
