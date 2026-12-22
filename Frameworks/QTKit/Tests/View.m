// Tests the movie view and layer through the Objective-C interface. What is expected is what
// the documentation says, or what the README lists as chosen. Nothing comes on screen: the
// window is never ordered in, and the general pasteboard is one of the test's own.
#import <AppKit/AppKit.h>
#import <CoreImage/CoreImage.h>
#import <QTKit/QTKit.h>
#import <objc/runtime.h>

static int failures;
#define CHECK(...) do { @autoreleasepool { if (!(__VA_ARGS__)) { fprintf(stderr, "%s:%d: failed: %s\n", __FILE_NAME__, __LINE__, #__VA_ARGS__); failures++; } } } while (0)
#define RAISES(exception, ...) do { NSString *raised = nil; \
    @try { __VA_ARGS__; } @catch (NSException *caught) { raised = caught.name; } \
    if (![raised isEqualToString:exception]) { fprintf(stderr, "%s:%d: raised %s: %s\n", __FILE_NAME__, __LINE__, raised.UTF8String, #__VA_ARGS__); failures++; } } while (0)

static NSPasteboard *pasteboard;
static NSPasteboard *testPasteboard(id self, SEL _cmd) { return pasteboard; }

static QTTime at(long long value) { return QTMakeTime(value, 600); }
/// A time in units of 1/600 second, whatever its scale.
static long long units(QTTime time) { return llround((double)time.timeValue * 600 / time.timeScale); }
static long long now(QTMovie *movie) { return units(movie.currentTime); }
static long long length(QTMovie *movie) { return units(movie.duration); }
static BOOL near(double a, double b, double by) { return fabs(a - b) <= by; }
static BOOL selected(QTMovie *movie, long long start, long long duration) { return units(movie.selectionStart) == start && units(movie.selectionDuration) == duration; }
static void choose(QTMovie *movie, long long start, long long duration) { [movie setSelection:QTMakeTimeRange(at(start), at(duration))]; }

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

/// An editable movie of 64 by 48: a second each of red, green and blue.
static QTMovie *colors(void) {
    QTMovie *movie = [[QTMovie alloc] initToWritableData:[NSMutableData data] error:NULL];
    for (NSColor *color in @[NSColor.redColor, NSColor.greenColor, NSColor.blueColor]) {
        [movie addImage:plain(color, 64, 48) forDuration:at(600) withAttributes:@{QTAddImageCodecType: @"jpeg", QTAddImageCodecQuality: @(codecHighQuality)}];
    }
    return movie;
}

/// Two seconds of a tone: a WAVE file, 16-bit, at 8 kHz.
static QTMovie *tone(void) {
    const uint32_t rate = 8000, bytes = rate * 4;
    struct __attribute__((packed)) { char riff[4]; uint32_t size; char wave[8]; uint32_t length; uint16_t kind, channels; uint32_t rate, speed; uint16_t align, bits; char data[4]; uint32_t count; } header = {
        "RIFF", 36 + bytes, "WAVEfmt ", 16, 1, 1, rate, rate * 2, 2, 16, "data", bytes };
    memcpy(header.riff, "RIFF", 4), memcpy(header.wave, "WAVEfmt ", 8), memcpy(header.data, "data", 4);
    NSMutableData *data = [NSMutableData dataWithBytes:&header length:sizeof header];
    for (uint32_t i = 0; i < rate * 2; i++) {
        int16_t sample = (int16_t)(8000 * sin(2 * M_PI * 440 * i / rate));
        [data appendBytes:&sample length:2];
    }
    return [QTMovie movieWithData:data error:NULL];
}

/// `r`, `g`, `b`, `w`, `-` for black, or `?` for something else.
static char name(NSColor *color) {
    NSColor *plain = [color colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    if (plain.alphaComponent < 0.5) return ' ';
    double red = plain.redComponent, green = plain.greenComponent, blue = plain.blueComponent, low = 0.35, high = 0.7;
    if (red < low && green < low && blue < low) return '-';
    if (red > high && green > high && blue > high) return 'w';
    return red > high && green < low && blue < low ? 'r' : green > high && red < 0.6 && blue < low ? 'g' : blue > high && red < low && green < low ? 'b' : '?';
}

static NSBitmapImageRep *drawn(NSView *view) {
    NSBitmapImageRep *image = [view bitmapImageRepForCachingDisplayInRect:view.bounds];
    [view cacheDisplayInRect:view.bounds toBitmapImageRep:image];
    return image;
}

/// The color a view draws at a point, measured from its bottom left.
static NSColor *colorAt(NSBitmapImageRep *image, NSView *view, CGFloat x, CGFloat y) {
    CGFloat scale = image.pixelsWide / view.bounds.size.width;
    return [image colorAtX:(NSInteger)(x * scale) y:(NSInteger)((view.bounds.size.height - y) * scale)];
}
static char tint(NSView *view, CGFloat x, CGFloat y) { return name(colorAt(drawn(view), view, x, y)); }

static char tintOf(QTMovie *movie, long long time) {
    NSImage *image = [movie frameImageAtTime:at(time)];
    return name([[NSBitmapImageRep imageRepWithData:image.TIFFRepresentation] colorAtX:32 y:24]);
}
/// The color of each second of a movie.
static NSString *seconds(QTMovie *movie) {
    NSMutableString *all = [NSMutableString string];
    for (long long time = 300; time < length(movie); time += 600) [all appendFormat:@"%c", tintOf(movie, time)];
    return all;
}
static BOOL has(QTMovie *movie, NSString *expected) { return [seconds(movie) isEqual:expected]; }

@interface QuietWindow : NSWindow
@property NSUInteger passed;
@end
@implementation QuietWindow
/// Counts the keys nothing took, where a window beeps.
- (void)noResponderFor:(SEL)action { self.passed++; }
@end

static QuietWindow *window;

static QTMovieView *viewOf(QTMovie *movie, CGFloat width, CGFloat height) {
    QTMovieView *view = [[QTMovieView alloc] initWithFrame:NSMakeRect(0, 0, width, height)];
    view.movie = movie;
    if (!window) {
        window = [[QuietWindow alloc] initWithContentRect:NSMakeRect(-5000, -5000, 400, 300) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:YES];
        window.releasedWhenClosed = NO;
    }
    window.contentView = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 400, 300)];
    [window.contentView addSubview:view];
    [window.undoManager removeAllActions];
    window.undoManager.groupsByEvent = NO;
    window.passed = 0;
    return view;
}

static void testDefaults(void) {
    QTMovieView *view = [[QTMovieView alloc] initWithFrame:NSMakeRect(10, 20, 320, 216)];
    CHECK(view.movie == nil && view.delegate == nil);
    CHECK(view.isControllerVisible && !view.isEditable && !view.preservesAspectRatio);
    CHECK([view.fillColor isEqual:NSColor.blackColor]);
    CHECK(view.areStepButtonsVisible && view.isVolumeButtonVisible);
    CHECK(!view.isBackButtonVisible && !view.isCustomButtonVisible && !view.isHotSpotButtonVisible && !view.isTranslateButtonVisible && !view.areZoomButtonsVisible);
    CHECK(view.acceptsFirstResponder && !view.mouseDownCanMoveWindow);
    CHECK(NSEqualRects(view.frame, NSMakeRect(10, 20, 320, 216)));
    CHECK([view conformsToProtocol:@protocol(NSUserInterfaceValidations)] && [view conformsToProtocol:@protocol(NSCoding)]);
}

static void testAccessors(void) {
    QTMovieView *view = [[QTMovieView alloc] initWithFrame:NSMakeRect(0, 0, 320, 216)];
#define ROUND(get, set) do { [view set:YES]; CHECK([view get]); [view set:NO]; CHECK(![view get]); [view set:YES]; } while (0)
    ROUND(preservesAspectRatio, setPreservesAspectRatio);
    ROUND(isControllerVisible, setControllerVisible);
    ROUND(isEditable, setEditable);
    ROUND(isBackButtonVisible, setBackButtonVisible);
    ROUND(isCustomButtonVisible, setCustomButtonVisible);
    ROUND(isHotSpotButtonVisible, setHotSpotButtonVisible);
    ROUND(areStepButtonsVisible, setStepButtonsVisible);
    ROUND(isTranslateButtonVisible, setTranslateButtonVisible);
    ROUND(isVolumeButtonVisible, setVolumeButtonVisible);
    ROUND(areZoomButtonsVisible, setZoomButtonsVisible);
    [view setShowsResizeIndicator:YES];
    view.fillColor = NSColor.greenColor;
    CHECK([view.fillColor isEqual:NSColor.greenColor]);
    view.fillColor = nil;
    CHECK(view.fillColor == nil);
    __weak QTMovie *released = nil;
    @autoreleasepool {
        QTMovie *movie = colors();
        released = movie;
        view.movie = movie;
        CHECK(view.movie == movie);
        view.movie = movie;
        // It isn't the view's to keep the delegate.
        NSObject *delegate = [NSObject new];
        view.delegate = delegate;
        CHECK(view.delegate == delegate);
        view.delegate = nil;
        CHECK(view.delegate == nil);
        view.movie = nil;
        CHECK(view.movie == nil);
    }
    CHECK(released == nil);
    @autoreleasepool {
        QTMovie *movie = colors();
        @autoreleasepool { [[QTMovieView alloc] initWithFrame:NSMakeRect(0, 0, 9, 9)].movie = movie; }
        // The view has gone, and the movie goes on without it.
        [movie setCurrentTime:at(600)];
        CHECK(now(movie) == 600);
    }
}

static void testGeometry(void) {
    QTMovieView *view = viewOf(colors(), 320, 216);
    CHECK(view.controllerBarHeight == 16);
    CHECK(NSEqualRects(view.movieControllerBounds, NSMakeRect(0, 0, 320, 16)) && NSEqualRects(view.movieBounds, NSMakeRect(0, 16, 320, 200)));
    view.preservesAspectRatio = YES;
    // 200 high is 267 wide, in the middle.
    CHECK(NSEqualRects(view.movieBounds, NSMakeRect(26, 16, 267, 200)));
    [view setFrameSize:NSMakeSize(64, 216)];
    CHECK(NSEqualRects(view.movieBounds, NSMakeRect(0, 92, 64, 48)));
    view.controllerVisible = NO;
    CHECK(view.controllerBarHeight == 0 && NSIsEmptyRect(view.movieControllerBounds) && NSEqualRects(view.movieBounds, NSMakeRect(0, 84, 64, 48)));
    view.controllerVisible = YES;
    // Without a movie, or a picture, there is no shape to keep.
    view.movie = nil;
    CHECK(NSEqualRects(view.movieBounds, NSMakeRect(0, 16, 64, 200)));
    view.movie = tone();
    CHECK(NSEqualRects(view.movieBounds, NSMakeRect(0, 16, 64, 200)));
    [view setFrameSize:NSMakeSize(64, 10)];
    CHECK(view.movieBounds.size.height == 0 && view.movieControllerBounds.size.height == 10);
}

static void testDrawing(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    CHECK(tint(view, 2, 20) == 'r' && tint(view, 160, 100) == 'r' && tint(view, 318, 214) == 'r');
    [movie setCurrentTime:at(700)];
    CHECK(tint(view, 160, 100) == 'g');
    [movie gotoEnd];
    CHECK(tint(view, 160, 100) == 'b');

    // Bars of the fill color where the movie isn't.
    view.preservesAspectRatio = YES;
    view.fillColor = NSColor.whiteColor;
    CHECK(tint(view, 10, 100) == 'w' && tint(view, 310, 100) == 'w' && tint(view, 30, 100) == 'b' && tint(view, 288, 100) == 'b');
    view.fillColor = NSColor.redColor;
    CHECK(tint(view, 10, 100) == 'r');
    view.fillColor = nil;
    CHECK(tint(view, 10, 100) == ' ' && tint(view, 160, 100) == 'b');
    CHECK(!view.isOpaque);
    view.fillColor = [NSColor colorWithPatternImage:plain(NSColor.redColor, 8, 8)];
    CHECK(tint(view, 10, 100) == 'r');
    view.fillColor = NSColor.greenColor;
    CHECK(view.isOpaque);
    view.movie = nil;
    CHECK(tint(view, 160, 100) == 'g');
    view.movie = tone();
    CHECK(tint(view, 160, 100) == 'g');

    // The bar covers nothing once it is hidden.
    view.movie = movie;
    view.preservesAspectRatio = NO;
    CHECK(tint(view, 160, 2) != 'b');
    view.controllerVisible = NO;
    CHECK(tint(view, 160, 2) == 'b');

    // An upright picture, in a flipped superview or not.
    QTMovie *halves = [[QTMovie alloc] initToWritableData:[NSMutableData data] error:NULL];
    NSImage *image = [NSImage imageWithSize:NSMakeSize(64, 64) flipped:NO drawingHandler:^BOOL(NSRect box) {
        [NSColor.blueColor set];
        NSRectFill(box);
        [NSColor.redColor set];
        NSRectFill(NSMakeRect(0, 32, 64, 32));
        return YES;
    }];
    [halves addImage:image forDuration:at(600) withAttributes:@{QTAddImageCodecType: @"jpeg", QTAddImageCodecQuality: @(codecHighQuality)}];
    view.movie = halves;
    CHECK(tint(view, 160, 200) == 'r' && tint(view, 160, 20) == 'b');
}

/// Remembers what was asked to be drawn again.
@interface CountingView : QTMovieView
@property NSRect dirty;
@end
@implementation CountingView
- (void)setNeedsDisplay:(BOOL)needs { self.dirty = self.bounds; [super setNeedsDisplay:needs]; }
- (void)setNeedsDisplayInRect:(NSRect)rect { self.dirty = NSUnionRect(self.dirty, NSIntersectionRect(rect, self.bounds)); [super setNeedsDisplayInRect:rect]; }
@end

static void testRedrawing(void) {
    QTMovie *movie = colors();
    CountingView *view = [[CountingView alloc] initWithFrame:NSMakeRect(0, 0, 320, 216)];
    view.movie = movie;
    NSRect bar = NSMakeRect(0, 0, 320, 16);
    view.dirty = NSZeroRect;
    [movie setCurrentTime:at(600)];
    CHECK(NSEqualRects(view.dirty, view.bounds));
    // A selection is seen in the bar only.
    view.dirty = NSZeroRect;
    choose(movie, 0, 600);
    CHECK(NSEqualRects(view.dirty, bar));
    view.fillColor = NSColor.redColor;
    CHECK(NSEqualRects(view.dirty, view.bounds));
    view.dirty = NSZeroRect;
    [movie play];
    CHECK(eventually(^BOOL { return NSEqualRects(view.dirty, view.bounds); }));
    [movie stop];
    view.movie = nil;
    view.dirty = NSZeroRect;
    [movie setCurrentTime:at(0)];
    CHECK(NSIsEmptyRect(view.dirty));
}

@interface Painter : NSObject
@property NSUInteger asked;
@property BOOL declines;
@property NSSize size;
@property __weak QTMovieView *view;
@property NSMenu *menu;
@end
@implementation Painter
- (CIImage *)view:(QTMovieView *)view willDisplayImage:(CIImage *)image {
    self.asked++;
    self.view = view;
    self.size = image.extent.size;
    return self.declines ? nil : [[CIImage imageWithColor:[CIColor colorWithRed:0 green:0 blue:1]] imageByCroppingToRect:image.extent];
}
@end
@interface MenuGiver : NSObject
@property NSMenu *menu;
@end
@implementation MenuGiver
- (NSMenu *)menuForEventDelegate:(NSEvent *)event { return self.menu; }
@end

static void testDelegate(void) {
    QTMovieView *view = viewOf(colors(), 320, 216);
    Painter *painter = [Painter new];
    view.delegate = painter;
    // AppKit may draw a view more than once for one picture of it.
    CHECK(tint(view, 160, 100) == 'b' && painter.asked > 0 && painter.view == view && painter.size.width >= 320);
    painter.declines = YES;
    painter.asked = 0;
    CHECK(tint(view, 160, 100) == 'r' && painter.asked > 0);
    painter.declines = NO;
    view.preservesAspectRatio = YES;
    CHECK(tint(view, 160, 100) == 'b' && tint(view, 10, 100) == '-');

    NSEvent *event = [NSEvent mouseEventWithType:NSEventTypeRightMouseDown location:NSMakePoint(50, 50) modifierFlags:0 timestamp:0 windowNumber:window.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1];
    NSMenu *menu = [view menuForEvent:event];
    CHECK([menu indexOfItemWithTarget:view andAction:@selector(cut:)] >= 0 && [menu indexOfItemWithTarget:view andAction:@selector(trim:)] >= 0);
    for (NSMenuItem *item in menu.itemArray) CHECK(item.isSeparatorItem || (item.title.length > 0 && [view respondsToSelector:item.action]));
    NSMenu *own = [NSMenu new];
    view.menu = own;
    CHECK([view menuForEvent:event] == own);
    MenuGiver *giver = [MenuGiver new];
    giver.menu = [NSMenu new];
    view.delegate = giver;
    CHECK([view menuForEvent:event] == giver.menu);
    giver.menu = nil;
    CHECK([view menuForEvent:event] == nil);
}

@interface Model : NSObject
@property QTMovie *movie;
@property BOOL shows, keeps, edits;
@property NSColor *color;
@end
@implementation Model
@end

static void testBindings(void) {
    QTMovieView *view = [[QTMovieView alloc] initWithFrame:NSMakeRect(0, 0, 320, 216)];
    NSArray *exposed = view.exposedBindings;
    CHECK([[exposed subarrayWithRange:NSMakeRange(0, 5)] isEqual:@[@"editable", @"movie", @"controllerVisible", @"preservesAspectRatio", @"fillColor"]]);
    CHECK([exposed containsObject:NSHiddenBinding] && [exposed containsObject:NSToolTipBinding]);
    CHECK([view valueClassForBinding:QTMovieViewMovieBinding] == QTMovie.class && [view valueClassForBinding:QTMovieViewFillColorBinding] == NSColor.class);
    CHECK([view valueClassForBinding:QTMovieViewControllerVisibleBinding] == NSNumber.class);

    Model *model = [Model new];
    model.movie = colors();
    model.color = NSColor.redColor;
    [view bind:QTMovieViewMovieBinding toObject:model withKeyPath:@"movie" options:nil];
    [view bind:QTMovieViewControllerVisibleBinding toObject:model withKeyPath:@"shows" options:nil];
    [view bind:QTMovieViewPreservesAspectRatioBinding toObject:model withKeyPath:@"keeps" options:nil];
    [view bind:QTMovieViewFillColorBinding toObject:model withKeyPath:@"color" options:nil];
    [view bind:@"editable" toObject:model withKeyPath:@"edits" options:nil];
    CHECK(view.movie == model.movie && !view.isControllerVisible && !view.preservesAspectRatio && !view.isEditable && [view.fillColor isEqual:NSColor.redColor]);
    model.shows = model.keeps = model.edits = YES;
    model.color = NSColor.blueColor;
    model.movie = nil;
    CHECK(view.movie == nil && view.isControllerVisible && view.preservesAspectRatio && view.isEditable && [view.fillColor isEqual:NSColor.blueColor]);
    CHECK([[view infoForBinding:QTMovieViewMovieBinding][NSObservedKeyPathKey] isEqual:@"movie"]);
    for (NSString *binding in @[@"movie", @"controllerVisible", @"preservesAspectRatio", @"fillColor", @"editable"]) [view unbind:binding];
    model.shows = NO;
    CHECK(view.isControllerVisible);
}

@interface OldSubview : NSView
@end
@implementation OldSubview
@end

static QTMovieView *unarchived(NSData *data) {
    NSKeyedUnarchiver *reader = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    reader.requiresSecureCoding = NO;
    return [reader decodeObjectForKey:@"view"];
}

static void testArchiving(void) {
    QTMovieView *view = [[QTMovieView alloc] initWithFrame:NSMakeRect(1, 2, 300, 200)];
    [view addSubview:[[OldSubview alloc] initWithFrame:NSMakeRect(0, 0, 30, 16)]];
    [view addSubview:[[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 30, 16)]];
    view.fillColor = NSColor.greenColor;
    view.controllerVisible = NO;
    view.preservesAspectRatio = view.editable = YES;
    view.movie = colors();
    NSKeyedArchiver *writer = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO];
    writer.outputFormat = NSPropertyListXMLFormat_v1_0;
    [writer setClassName:@"QTMovieControllerView" forClass:OldSubview.class];
    [writer encodeObject:view forKey:@"view"];
    NSData *data = writer.encodedData;
    NSString *text = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    for (NSString *key in @[@"kCoderMovie", @"kCoderFillColor", @"kCoderEditable", @"kCoderControllerVisible", @"kCoderPreservesAspectRatio"])
        CHECK([text containsString:[NSString stringWithFormat:@"<key>%@</key>", key]]);
    // The flags are objects of their own, not values in the view's entry.
    NSUInteger entries = 0;
    for (NSDictionary *entry in [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL][@"$objects"]) {
        if (![entry isKindOfClass:NSDictionary.class] || !entry[@"kCoderEditable"]) continue;
        entries++;
        for (NSString *key in @[@"kCoderEditable", @"kCoderControllerVisible", @"kCoderPreservesAspectRatio"]) CHECK(![entry[key] isKindOfClass:NSNumber.class]);
    }
    CHECK(entries == 1);
    QTMovieView *again = unarchived(data);
    CHECK(NSEqualRects(again.frame, view.frame) && [again.fillColor isEqual:NSColor.greenColor]);
    CHECK(!again.isControllerVisible && again.preservesAspectRatio && again.isEditable);
    CHECK(has(again.movie, @"rgb"));
    CHECK(again.subviews.count == 1 && [again.subviews.firstObject isKindOfClass:NSTextField.class]);

    // As Interface Builder left it: an empty movie, and the settings it starts with.
    QTMovieView *fresh = [[QTMovieView alloc] initWithFrame:NSMakeRect(0, 0, 9, 9)];
    fresh.movie = [QTMovie movie];
    again = unarchived([NSKeyedArchiver archivedDataWithRootObject:fresh requiringSecureCoding:NO error:NULL]);
    CHECK(again == nil);
    writer = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO];
    [writer encodeObject:fresh forKey:@"view"];
    again = unarchived(writer.encodedData);
    CHECK(again.isControllerVisible && !again.preservesAspectRatio && !again.isEditable && [again.fillColor isEqual:NSColor.blackColor]);
    CHECK(again.movie != nil && length(again.movie) == 0);
}

static NSEvent *mouse(NSEventType type, CGFloat x, CGFloat y, NSEventModifierFlags flags) {
    return [NSEvent mouseEventWithType:type location:NSMakePoint(x, y) modifierFlags:flags timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1];
}
static void click(QTMovieView *view, CGFloat x, CGFloat y, NSEventModifierFlags flags) {
    [view mouseDown:mouse(NSEventTypeLeftMouseDown, x, y, flags)];
    [view mouseUp:mouse(NSEventTypeLeftMouseUp, x, y, flags)];
}

/// The buttons are 18 points wide: volume and play from the left, the two steps at the right.
static void testMouse(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    click(view, 27, 8, 0);
    CHECK(movie.rate == 1 && window.firstResponder == view);
    click(view, 27, 8, 0);
    CHECK(movie.rate == 0);
    [movie gotoBeginning];
    click(view, 311, 8, 0);
    CHECK(now(movie) == 600);
    click(view, 293, 8, 0);
    CHECK(now(movie) == 0);
    // The line is from 41 to 279, less the playhead's ends.
    click(view, 160, 8, 0);
    CHECK(near(now(movie), 900, 8) && selected(movie, 0, 0));
    [view mouseDown:mouse(NSEventTypeLeftMouseDown, 41, 8, 0)];
    CHECK(now(movie) == 0);
    [view mouseDragged:mouse(NSEventTypeLeftMouseDragged, 500, 100, 0)];
    CHECK(now(movie) == 1800);
    [view mouseUp:mouse(NSEventTypeLeftMouseUp, 41, 8, 0)];
    CHECK(now(movie) == 0);
    click(view, 160, 8, NSEventModifierFlagShift);
    CHECK(units(movie.selectionStart) == 0 && near(units(movie.selectionEnd), 900, 8));
    // The selection and the playhead are drawn.
    [movie gotoEnd];
    NSColor *inside = [colorAt(drawn(view), view, 100, 8) colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    NSColor *outside = [colorAt(drawn(view), view, 220, 8) colorUsingColorSpace:NSColorSpace.sRGBColorSpace];
    CHECK(inside.blueComponent > inside.redComponent + 0.2 && near(outside.blueComponent, outside.redComponent, 0.1));

    // A held step button goes on.
    [movie gotoBeginning];
    [view mouseDown:mouse(NSEventTypeLeftMouseDown, 311, 8, 0)];
    CHECK(now(movie) == 600);
    CHECK(eventually(^BOOL { return now(movie) == 1200; }));
    [view mouseUp:mouse(NSEventTypeLeftMouseUp, 311, 8, 0)];

    // Without sound the volume button does nothing, and nothing in the bar does once it is hidden.
    click(view, 9, 8, 0);
    CHECK(movie.volume == 1);
    view.controllerVisible = NO;
    click(view, 27, 8, 0);
    CHECK(movie.rate == 0);
    view.controllerVisible = YES;
    [view setStepButtonsVisible:NO];
    [movie gotoBeginning];
    click(view, 311, 8, 0);
    CHECK(near(now(movie), 1774, 8));

    QTMovie *sound = tone();
    view.movie = sound;
    [view mouseDown:mouse(NSEventTypeLeftMouseDown, 9, 8, 0)];
    CHECK(tint(view, 3, 60) == 'w');
    [view mouseDragged:mouse(NSEventTypeLeftMouseDragged, 9, 52, 0)];
    CHECK(near(sound.volume, 0.5, 0.01));
    [view mouseUp:mouse(NSEventTypeLeftMouseUp, 9, 52, 0)];
    CHECK(near(sound.volume, 0.5, 0.01) && tint(view, 3, 60) == '-');
    view.movie = nil;
    click(view, 27, 8, 0);
}

static void press(QTMovieView *view, unichar character, NSEventModifierFlags flags) {
    NSString *text = [NSString stringWithCharacters:&character length:1];
    [view keyDown:[NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:flags timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:window.windowNumber context:nil characters:text charactersIgnoringModifiers:text isARepeat:NO keyCode:0]];
}

static void testKeys(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    press(view, ' ', 0);
    CHECK(movie.rate == 1);
    press(view, ' ', 0);
    CHECK(movie.rate == 0);
    [movie gotoBeginning];
    press(view, NSRightArrowFunctionKey, NSEventModifierFlagFunction | NSEventModifierFlagNumericPad);
    CHECK(now(movie) == 600);
    press(view, NSRightArrowFunctionKey, NSEventModifierFlagShift);
    CHECK(now(movie) == 1200 && selected(movie, 600, 600));
    press(view, NSLeftArrowFunctionKey, 0);
    CHECK(now(movie) == 600 && selected(movie, 600, 600) && window.passed == 0);
    // Keys that mean nothing go on to the window, as does Delete while editing isn't allowed.
    press(view, 'x', 0);
    press(view, ' ', NSEventModifierFlagCommand);
    press(view, NSDeleteCharacter, 0);
    CHECK(window.passed == 3 && movie.rate == 0 && has(movie, @"rgb"));
    view.editable = YES;
    [window.undoManager beginUndoGrouping];
    press(view, NSDeleteCharacter, 0);
    [window.undoManager endUndoGrouping];
    CHECK(has(movie, @"rb"));

    QTMovie *sound = tone();
    view.movie = sound;
    press(view, NSDownArrowFunctionKey, 0);
    CHECK(near(sound.volume, 0.9, 0.001));
    press(view, NSUpArrowFunctionKey, 0);
    CHECK(sound.volume == 1);
}

static void testActions(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    [view play:nil];
    CHECK(movie.rate == 1);
    [view play:nil];
    CHECK(movie.rate == 1);
    CHECK(eventually(^BOOL { return now(movie) > 0; }));
    [view pause:nil];
    [view pause:nil];
    CHECK(movie.rate == 0);
    [view gotoEnd:nil];
    CHECK(now(movie) == 1800);
    [view gotoBeginning:nil];
    CHECK(now(movie) == 0);
    choose(movie, 600, 300);
    [view gotoNextSelectionPoint:nil];
    CHECK(now(movie) == 600);
    [view gotoNextSelectionPoint:nil];
    CHECK(now(movie) == 900);
    [view gotoPreviousSelectionPoint:nil];
    CHECK(now(movie) == 600);
    [view stepForward:nil];
    CHECK(now(movie) == 1200);
    [view stepBackward:nil];
    CHECK(now(movie) == 600);
    [movie setAttribute:[NSValue valueWithQTTime:at(1200)] forKey:QTMoviePosterTimeAttribute];
    [view gotoPosterFrame:nil];
    CHECK(now(movie) == 1200);
    [view selectAll:nil];
    CHECK(selected(movie, 0, 1800));
    [view selectNone:nil];
    CHECK(units(movie.selectionDuration) == 0 && now(movie) == 1200);
    view.movie = nil;
    for (NSString *action in @[@"play:", @"pause:", @"gotoEnd:", @"selectAll:", @"cut:", @"paste:", @"trim:"]) [view tryToPerform:NSSelectorFromString(action) with:nil];
}

/// Does an edit as the event loop would, in an undo group of its own.
static void edit(QTMovieView *view, SEL action) {
    [window.undoManager beginUndoGrouping];
    [view tryToPerform:action with:nil];
    [window.undoManager endUndoGrouping];
}

static QTMovie *pasted(void) { return [QTMovie movieWithPasteboard:pasteboard error:NULL]; }

static void testEditing(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    NSUndoManager *undo = window.undoManager;
    view.editable = YES;
    // A second of green on the pasteboard, first as the selection, then as the picture showing.
    choose(movie, 600, 600);
    [view copy:nil];
    CHECK([pasteboard.types containsObject:QTMoviePasteboardType] && has(pasted(), @"g") && has(movie, @"rgb") && !undo.canUndo);
    choose(movie, 0, 0);
    [movie setCurrentTime:at(1500)];
    [view copy:nil];
    CHECK(has(pasted(), @"b"));

    choose(movie, 0, 600);
    edit(view, @selector(cut:));
    CHECK(has(movie, @"gb") && has(pasted(), @"r") && undo.canUndo && [undo.undoActionName isEqual:@"Cut"]);
    [undo undo];
    CHECK(has(movie, @"rgb") && selected(movie, 0, 600) && undo.canRedo);
    [undo redo];
    CHECK(has(movie, @"gb") && !undo.canRedo);

    [movie setCurrentTime:at(600)];
    edit(view, @selector(paste:));
    CHECK(has(movie, @"grb") && selected(movie, 600, 600) && [undo.undoActionName isEqual:@"Paste"]);
    [undo undo];
    [undo undo];
    CHECK(has(movie, @"rgb"));

    choose(movie, 600, 1200);
    edit(view, @selector(replace:));
    CHECK(has(movie, @"rr"));
    [undo undo];
    choose(movie, 0, 0);
    edit(view, @selector(replace:));
    CHECK(has(movie, @"r"));
    [undo undo];

    choose(movie, 600, 600);
    edit(view, @selector(trim:));
    CHECK(has(movie, @"g"));
    [undo undo];
    choose(movie, 0, 0);
    [movie setCurrentTime:at(1300)];
    edit(view, @selector(trim:));
    CHECK(has(movie, @"b"));
    [undo undo];

    [movie setCurrentTime:at(600)];
    edit(view, @selector(delete:));
    CHECK(has(movie, @"rb") && has(pasted(), @"g"));
    [undo undo];
    CHECK(has(movie, @"rgb"));

    // Sound added beside the pictures.
    NSUInteger tracks = movie.tracks.count;
    QTMovieView *other = [[QTMovieView alloc] initWithFrame:NSMakeRect(0, 0, 100, 16)];
    QTMovie *sound = tone();
    other.movie = sound;
    [other selectAll:nil];
    [other copy:nil];
    [movie setCurrentTime:at(300)];
    edit(view, @selector(add:));
    QTTrack *added = movie.tracks.lastObject;
    CHECK(movie.tracks.count == tracks + 1 && has(movie, @"rgb"));
    CHECK(units([[added attributeForKey:QTTrackRangeAttribute] QTTimeRangeValue].duration) == 1200 || units([[added attributeForKey:QTTrackRangeAttribute] QTTimeRangeValue].duration) == 1500);
    [undo undo];
    CHECK(movie.tracks.count == tracks && added.movie == nil);
    choose(movie, 600, 600);
    edit(view, @selector(addScaled:));
    CHECK(movie.tracks.count == tracks + 1 && length(movie) == 1800 && selected(movie, 600, 600));
    [undo undo];

    // Undoing still works on the movie it was for, once the view shows another.
    choose(movie, 0, 600);
    edit(view, @selector(cut:));
    view.movie = nil;
    [undo undo];
    CHECK(has(movie, @"rgb"));

    // Nothing to paste.
    view.movie = movie;
    [undo removeAllActions];
    [pasteboard clearContents];
    edit(view, @selector(paste:));
    edit(view, @selector(replace:));
    CHECK(has(movie, @"rgb"));
}

static void testUneditable(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    choose(movie, 0, 600);
    // The movie can be edited, but not here.
    [view cut:nil];
    CHECK(has(movie, @"rgb"));
    view.editable = YES;
    [movie setAttribute:@NO forKey:QTMovieEditableAttribute];
    [view copy:nil];
    CHECK(has(pasted(), @"r"));
    RAISES(QTMovieUneditableException, [view cut:nil]);
    @try { [view cut:nil]; } @catch (NSException *caught) { CHECK([caught.reason hasPrefix:@"-[QTMovieView cut:]"]); }
    RAISES(QTMovieUneditableException, [view paste:nil]);
    RAISES(QTMovieUneditableException, [view delete:nil]);
    RAISES(QTMovieUneditableException, [view add:nil]);
    RAISES(QTMovieUneditableException, [view addScaled:nil]);
    RAISES(QTMovieUneditableException, [view replace:nil]);
    RAISES(QTMovieUneditableException, [view trim:nil]);
    CHECK(has(movie, @"rgb"));
}

static BOOL valid(QTMovieView *view, NSString *action) {
    return [view validateUserInterfaceItem:[[NSMenuItem alloc] initWithTitle:@"" action:NSSelectorFromString(action) keyEquivalent:@""]];
}
static BOOL all(QTMovieView *view, NSString *actions, BOOL expected) {
    for (NSString *action in [actions componentsSeparatedByString:@" "]) {
        if (valid(view, action) != expected) { fprintf(stderr, "%s should be %d\n", action.UTF8String, expected); return NO; }
    }
    return YES;
}

static void testValidation(void) {
    QTMovie *movie = colors();
    QTMovieView *view = viewOf(movie, 320, 216);
    NSString *going = @"gotoBeginning: gotoEnd: gotoNextSelectionPoint: gotoPreviousSelectionPoint: gotoPosterFrame: stepForward: stepBackward: selectAll: copy:";
    NSString *taking = @"cut: delete: trim:", *putting = @"paste: add: addScaled: replace:";
    [pasteboard clearContents];
    CHECK(all(view, going, YES) && all(view, @"play:", YES) && all(view, @"pause: selectNone:", NO) && all(view, taking, NO) && all(view, putting, NO));
    view.editable = YES;
    CHECK(all(view, taking, YES) && all(view, putting, NO));
    [view copy:nil];
    CHECK(all(view, putting, YES));
    [view selectAll:nil];
    [view play:nil];
    CHECK(all(view, @"pause: selectNone:", YES) && all(view, @"play:", NO));
    [view pause:nil];
    [movie setAttribute:@NO forKey:QTMovieEditableAttribute];
    CHECK(all(view, taking, NO) && all(view, putting, NO) && all(view, going, YES));
    view.movie = tone();
    CHECK(all(view, @"stepForward: stepBackward: copy:", NO) && all(view, @"play: selectAll:", YES));
    view.movie = nil;
    CHECK(all(view, going, NO) && all(view, taking, NO) && all(view, putting, NO) && all(view, @"play: pause: selectNone:", NO));
    CHECK(valid(view, @"print:"));
}

static char contents(CALayer *layer) {
    CGImageRef image = (__bridge CGImageRef)layer.contents;
    return image ? name([[[NSBitmapImageRep alloc] initWithCGImage:image] colorAtX:32 y:24]) : 0;
}

static void testLayer(void) {
    QTMovieLayer *empty = [QTMovieLayer layer];
    CHECK([empty isKindOfClass:QTMovieLayer.class] && empty.movie == nil && empty.contents == nil);
    QTMovie *movie = colors();
    empty.movie = movie;
    CHECK(empty.movie == movie && movie.rate == 0 && contents(empty) == 'r');
    [movie setCurrentTime:at(700)];
    CHECK(contents(empty) == 'g');
    CHECK(CGImageGetWidth((__bridge CGImageRef)empty.contents) == 64);
    empty.movie = nil;
    CHECK(empty.movie == nil && empty.contents == nil);

    // Made with a movie, it plays it from the start.
    [movie setCurrentTime:at(1200)];
    [movie setAttribute:@2 forKey:QTMoviePreferredRateAttribute];
    QTMovieLayer *layer = [QTMovieLayer layerWithMovie:movie];
    CHECK([layer isKindOfClass:QTMovieLayer.class] && layer.movie == movie && movie.rate == 1 && now(movie) < 600);
    CHECK(eventually(^BOOL { return contents(layer) == 'g'; }));
    [movie stop];
    layer = [[QTMovieLayer alloc] initWithMovie:colors()];
    CHECK(layer.movie.rate == 1 && contents(layer) == 'r');
    [layer.movie stop];
    CHECK([[[QTMovieLayer alloc] initWithLayer:layer] movie] == layer.movie);
    layer.movie = tone();
    CHECK(layer.contents == nil);

    __weak QTMovieLayer *released = nil;
    @autoreleasepool {
        QTMovieLayer *temporary = [QTMovieLayer layer];
        temporary.movie = movie;
        released = temporary;
    }
    CHECK(released == nil);
    [movie gotoBeginning];
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSApp.activationPolicy = NSApplicationActivationPolicyProhibited;
        pasteboard = [NSPasteboard pasteboardWithUniqueName];
        method_setImplementation(class_getClassMethod(NSPasteboard.class, @selector(generalPasteboard)), (IMP)testPasteboard);
        for (NSValue *test in @[[NSValue valueWithPointer:testDefaults], [NSValue valueWithPointer:testAccessors], [NSValue valueWithPointer:testGeometry],
                                [NSValue valueWithPointer:testDrawing], [NSValue valueWithPointer:testRedrawing], [NSValue valueWithPointer:testDelegate],
                                [NSValue valueWithPointer:testBindings], [NSValue valueWithPointer:testArchiving], [NSValue valueWithPointer:testMouse],
                                [NSValue valueWithPointer:testKeys], [NSValue valueWithPointer:testActions], [NSValue valueWithPointer:testEditing],
                                [NSValue valueWithPointer:testUneditable], [NSValue valueWithPointer:testValidation], [NSValue valueWithPointer:testLayer]]) {
            @autoreleasepool { ((void (*)(void))test.pointerValue)(); }
        }
        CHECK(!window.isVisible);
        [pasteboard releaseGlobally];
        if (failures) { fprintf(stderr, "%d checks of the movie view failed\n", failures); return 1; }
        puts("QTKit's movie view and layer work");
    }
    return 0;
}
