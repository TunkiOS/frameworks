// What the framework exports and no header declares, as a program that knows the names sees
// it. With COMPARE_SYSTEM it runs against the system's QTKit. Everything here was observed
// there, on macOS 27.0.1, so both have to pass.
#import <AppKit/AppKit.h>
#import <CoreMedia/CoreMedia.h>
#import <QTKit/QTKit.h>
#import <objc/runtime.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { failures++; fprintf(stderr, "%s:%d: %s\n", __FILE__, __LINE__, #condition); } } while (0)
#define NEW(name) [[NSClassFromString(@name) alloc] init]

extern NSError *QTErrorFromOSStatus(OSStatus status);
extern NSString *QTMediaTypeStringForOSType(OSType type);
extern NSString *QTLocalizedStringFromKey(NSString *key);
extern NSString *QTLocalizedStringFromTable(NSString *key, NSString *table);
extern NSString *QTLocalizedStringFromErrorCode(NSInteger code);
extern NSDictionary *QTGetResolvedImageConsumerAttributes(NSArray *attributes);
extern BOOL QTKitCanUseIOSurface(void);
extern void QTGetComponentsFromFloatTime(double time, SInt64 *days, SInt64 *hours, SInt64 *minutes, SInt64 *seconds, double *fraction);
extern void QTGetComponentsFromRationalTime(SInt64 value, SInt64 scale, SInt64 *days, SInt64 *hours, SInt64 *minutes, SInt64 *seconds, SInt64 *units);
extern CFTypeRef QTTimeFormatterCreate(CFAllocatorRef allocator, CFLocaleRef locale);
extern CFTypeID QTTimeFormatterGetTypeID(void);
extern CFLocaleRef QTTimeFormatterGetLocale(CFTypeRef formatter);
extern CFTypeRef QTTimeFormatterCopyProperty(CFTypeRef formatter, CFStringRef key);
extern void QTTimeFormatterSetProperty(CFTypeRef formatter, CFStringRef key, CFTypeRef value);
extern CFStringRef QTTimeFormatterCreateStringFromFloatTime(CFAllocatorRef allocator, CFTypeRef formatter, double time);
extern CFStringRef QTTimeFormatterCreateStringFromRationalTime(CFAllocatorRef allocator, CFTypeRef formatter, SInt64 value, SInt64 scale);
extern Boolean QTTimeFormatterGetFloatTimeFromString(CFTypeRef formatter, CFStringRef string, CFRange *range, double *time);
extern Boolean QTTimeFormatterGetRationalTimeFromString(CFTypeRef formatter, CFStringRef string, CFRange *range, void *time);
extern void QTUIDraw(CGRect rect, CGContextRef context, NSDictionary *options);
extern NSInteger QTUIHitTest(CGRect rect, CGPoint point, NSDictionary *options);
extern CFDictionaryRef QTUICopyMeasurements(CGRect rect, NSDictionary *options, NSSet *keys);

// The methods of the classes, for the compiler.
@interface NSObject (Undeclared)
+ (id)hotspotWithProxy:(int)proxy;
+ (id)nodeWithProxy:(int)proxy;
+ (id)streamWithProxy:(int)proxy;
+ (id)hotspotEnumeratorWithNode:(id)node;
+ (id)nodeEnumeratorWithMovie:(id)movie;
+ (id)mediaKeys;
+ (id)qtUtilities;
+ (NSString *)_qtrainforestPortNameFromQTTrackType:(NSString *)type;
+ (UInt32)_qtrainforestTrackTypeFromQTTrackType:(NSString *)type;
+ (BOOL)boolForType:(NSString *)type defaultValue:(BOOL)value;
- (id)initWithDisplayID:(CGDirectDisplayID)display;
- (id)initWithAudioStreamBasicDescription:(AudioStreamBasicDescription)description channelLayout:(NSData *)layout magicCookie:(NSData *)cookie;
- (id)initWithCodecType:(UInt32)codec sizeMode:(NSInteger)mode width:(NSInteger)width height:(NSInteger)height vtCompressionProperties:(NSDictionary *)properties;
@end

@protocol Undeclared <NSObject>
@property double minValue, maxValue, trackMagnitude;
@property QTTimeRange timeRange;
@property (copy) NSArray *highlightedTimeRanges;
@property (copy) NSArray<id<Undeclared>> *items;
@property NSSize minSize, maxSize;
@property (retain) NSView *view;
@property (readonly) NSView *groupView;
@property (getter=isHidden) BOOL hidden;
@property NSUInteger backgroundStyle, style;
@property double contentBorderPosition, duration, time, rate;
@property (readonly) double updateInterval;
- (void)setQTTimeValue:(QTTime)time;
- (NSRect)knobRectAtValue:(double)value withFrame:(NSRect)frame inView:(NSView *)view;
- (NSRect)mouseTrackingRectWithFrame:(NSRect)frame inView:(NSView *)view;
- (NSPoint)pointAtValue:(double)value withFrame:(NSRect)frame inView:(NSView *)view;
- (double)valueAtPoint:(NSPoint)point withFrame:(NSRect)frame inView:(NSView *)view;
- (NSPoint)pointAtTime:(QTTime)time withFrame:(NSRect)frame inView:(NSView *)view;
- (QTTime)timeAtPoint:(NSPoint)point withFrame:(NSRect)frame inView:(NSView *)view;
- (BOOL)startTrackingAt:(NSPoint)point inRect:(NSRect)rect ofView:(NSView *)view;
- (BOOL)continueTracking:(NSPoint)last at:(NSPoint)point inRect:(NSRect)rect ofView:(NSView *)view;
- (void)stopTracking:(NSPoint)last at:(NSPoint)point inRect:(NSRect)rect ofView:(NSView *)view mouseIsUp:(BOOL)isUp;
- (void)layoutIfNeeded;
- (NSRect)rectForItemAtIndex:(NSUInteger)index;
- (void)getRects:(NSRect *)rects forItemsAtIndexes:(NSIndexSet *)indexes;
- (NSUInteger)QTHUD_backgroundTintForRect:(NSRect)rect;
- (NSString *)stringFromTimeInterval:(double)time;
- (double)timeIntervalFromString:(NSString *)string;
- (QTTime)QTTimeFromString:(NSString *)string;
- (CMTime)CMTimeFromString:(NSString *)string;
@end

static BOOL isClose(double a, double b) { return a == b || fabs(a - b) < 1e-4; }
static BOOL isRect(NSRect rect, double x, double y, double width, double height) {
    return isClose(rect.origin.x, x) && isClose(rect.origin.y, y) && isClose(rect.size.width, width) && isClose(rect.size.height, height);
}

static void checkFunctions(void) {
    CHECK(QTErrorFromOSStatus(0) == nil);
    NSError *error = QTErrorFromOSStatus(-43);
    CHECK([error.domain isEqual:NSOSStatusErrorDomain] && error.code == -43);
    CHECK([QTMediaTypeStringForOSType('vide') isEqual:@"vide"] && [QTMediaTypeStringForOSType(0x80818283) isEqual:@"ÄÅÇÉ"]);
    CHECK(QTMediaTypeStringForOSType(0).length == 0 && QTMediaTypeStringForOSType(1).length == 1);
    CHECK([QTLocalizedStringFromKey(@"Undo") isEqual:@"Undo"] && [QTLocalizedStringFromKey(nil) isEqual:@""]);
    CHECK([QTLocalizedStringFromTable(@"Undo", @"Localizable") isEqual:@"Undo"]);
    CHECK(QTLocalizedStringFromErrorCode(-43) == nil);
    CHECK([QTGetResolvedImageConsumerAttributes(@[]) isEqual:@{}]);
    CHECK(!QTKitCanUseIOSurface());

    SInt64 days, hours, minutes, seconds, units;
    double fraction;
    QTGetComponentsFromFloatTime(-90061.75, &days, &hours, &minutes, &seconds, &fraction);
    CHECK(days == -1 && hours == -1 && minutes == -1 && seconds == -1 && fraction == -0.75);
    QTGetComponentsFromFloatTime(INFINITY, &days, &hours, &minutes, &seconds, &fraction);
    CHECK(days == INT64_MIN && seconds == INT64_MIN && isnan(fraction));
    QTGetComponentsFromRationalTime(3661250, 1000, &days, &hours, &minutes, &seconds, &units);
    CHECK(days == 0 && hours == 1 && minutes == 1 && seconds == 1 && units == 250);
    QTGetComponentsFromRationalTime(-3661250, 1000, &days, &hours, &minutes, &seconds, &units);
    CHECK(days == 0 && hours == -1 && minutes == -1 && seconds == -1 && units == -250);
}

static void checkFormatter(void) {
    CHECK(QTTimeFormatterCreate(NULL, NULL) == NULL && QTTimeFormatterGetTypeID() == 0);
    CHECK(QTTimeFormatterGetLocale(NULL) == NULL && QTTimeFormatterCopyProperty(NULL, CFSTR("a")) == NULL);
    QTTimeFormatterSetProperty(NULL, CFSTR("a"), CFSTR("b"));
    CHECK(CFStringGetLength(QTTimeFormatterCreateStringFromFloatTime(NULL, NULL, 61)) == 0);
    CHECK(CFStringGetLength(QTTimeFormatterCreateStringFromRationalTime(NULL, NULL, 61, 1)) == 0);
    double time = 7;
    CHECK(!QTTimeFormatterGetFloatTimeFromString(NULL, CFSTR("1:01"), NULL, &time) && time == 7);
    CHECK(!QTTimeFormatterGetRationalTimeFromString(NULL, CFSTR("1:01"), NULL, &time) && time == 7);

    NSFormatter<Undeclared> *formatter = NEW("QTHUDTimeFormatter");
    CHECK([[formatter valueForKey:@"componentOrder"] isEqual:@1] && [[formatter valueForKey:@"maximumFractionDigits"] isEqual:@(NSUIntegerMax)]);
    CHECK([[formatter valueForKey:@"optionalComponents"] isEqual:NSSet.set] && [formatter valueForKey:@"locale"] == nil);
    CHECK([[formatter stringFromTimeInterval:61] isEqual:@""] && [[formatter stringForObjectValue:@61] isEqual:@""] && [[formatter stringForObjectValue:nil] isEqual:@""]);
    CHECK(isnan([formatter timeIntervalFromString:@"1:01"]) && CMTIME_IS_INDEFINITE([formatter CMTimeFromString:@"1:01"]));
    QTTime parsed = [formatter QTTimeFromString:@"1:01"];
    CHECK(parsed.timeValue == 0 && parsed.timeScale == 1 && parsed.flags == 1);
    id object = nil;
    CHECK(![formatter getObjectValue:&object forString:@"1:01" errorDescription:NULL] && object == nil);

    NSSet *all = [NSSet setWithArray:@[ @"QTHUDTimeFormatterComponentDays", @"QTHUDTimeFormatterComponentHours", @"QTHUDTimeFormatterComponentMinutes", @"QTHUDTimeFormatterComponentSeconds" ]];
    NSDictionary *settings = @{ @"componentSeparator": @";", @"decimalSeparator": @",", @"maximum": @9, @"minimumIntegerDigits": @2, @"negativePrefix": @"(",
                                @"requiredComponents": all, @"optionalComponents": [NSSet setWithObject:@"QTHUDTimeFormatterComponentHours"], @"usesDigitGroupingSeparator": @YES };
    [formatter setValue:@0 forKey:@"componentOrder"];
    CHECK([[formatter valueForKey:@"componentOrder"] isEqual:@1]);
    [formatter setValuesForKeysWithDictionary:settings];
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:formatter requiringSecureCoding:NO error:NULL];
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    unarchiver.requiresSecureCoding = NO;
    for (id other in @[ formatter, [formatter copy], [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey] ])
        for (NSString *key in settings) CHECK([[other valueForKey:key] isEqual:settings[key]]);
    // Each component has a bit in the archive.
    NSDictionary *archive = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL][@"$objects"][1];
    CHECK([archive[@"QTHUDTimeFormatterRequiredComponentsKey"] isEqual:@15] && [archive[@"QTHUDTimeFormatterOptionalComponentsKey"] isEqual:@4]);
    for (NSString *part in all) {
        [formatter setValue:[NSSet setWithObject:part] forKey:@"optionalComponents"];
        data = [NSKeyedArchiver archivedDataWithRootObject:formatter requiringSecureCoding:NO error:NULL];
        archive = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL][@"$objects"][1];
        NSNumber *bit = @{ @"Seconds": @1, @"Minutes": @2, @"Hours": @4, @"Days": @8 }[[part substringFromIndex:@"QTHUDTimeFormatterComponent".length]];
        CHECK([archive[@"QTHUDTimeFormatterOptionalComponentsKey"] isEqual:bit]);
    }
}

static void checkNothing(void) {
    for (NSString *name in @[ @"QTAudioCompressionOptions", @"QTVideoCompressionOptions", @"QTCaptureScreenInput", @"QTHotspot", @"QTHotspotEnumerator", @"QTMediaKeys", @"QTMoviePlaybackController",
                              @"QTMovieUndoOperation", @"QTMovieVideoProviderQuartzComposerOnly", @"QTMutableExportOptions", @"QTNode", @"QTNodeEnumerator",
                              @"QTPixelBufferConverter", @"QTStream", @"QTUtilities" ]) {
        Class class = NSClassFromString(name);
        CHECK(class != Nil && [[class alloc] init] == nil);
    }
    // This one takes after its superclass, which the system's no longer makes any of.
    CHECK([NSClassFromString(@"QTMutableMetadataItem") superclass] == QTMetadataItem.class);
    CHECK([NSClassFromString(@"QTHotspot") hotspotWithProxy:1] == nil && [NSClassFromString(@"QTNode") nodeWithProxy:1] == nil);
    CHECK([NSClassFromString(@"QTStream") streamWithProxy:1] == nil && [NSClassFromString(@"QTHotspotEnumerator") hotspotEnumeratorWithNode:@""] == nil);
    CHECK([NSClassFromString(@"QTNodeEnumerator") nodeEnumeratorWithMovie:@""] == nil);
    CHECK([NSClassFromString(@"QTMediaKeys") mediaKeys] == nil && ![NSClassFromString(@"QTMediaKeys") boolForType:@"a" defaultValue:YES]);
    CHECK([NSClassFromString(@"QTUtilities") qtUtilities] == nil);
    Class options = NSClassFromString(@"QTMutableExportOptions");
    CHECK([options _qtrainforestPortNameFromQTTrackType:QTMediaTypeVideo] == nil && [options _qtrainforestTrackTypeFromQTTrackType:QTMediaTypeVideo] == 0);
    CHECK([[NSClassFromString(@"QTCaptureScreenInput") alloc] initWithDisplayID:CGMainDisplayID()] == nil);
    AudioStreamBasicDescription sound = { 44100, 'aac ', 0, 0, 1024, 0, 2, 0, 0 };
    CHECK([[NSClassFromString(@"QTAudioCompressionOptions") alloc] initWithAudioStreamBasicDescription:sound channelLayout:nil magicCookie:nil] == nil);
    CHECK([[NSClassFromString(@"QTVideoCompressionOptions") alloc] initWithCodecType:'avc1' sizeMode:0 width:64 height:48 vtCompressionProperties:nil] == nil);
}

static NSRect measured(NSRect rect, NSDictionary *options, NSString *name) {
    NSString *key = [NSString stringWithFormat:@"QTUIMeasurement%@Key", name];
    NSDictionary *all = CFBridgingRelease(QTUICopyMeasurements(rect, options, [NSSet setWithObject:key]));
    CGRect result = CGRectZero;
    if (!all[key]) return CGRectMake(-1, -1, -1, -1);
    if (!CGRectMakeWithDictionaryRepresentation((CFDictionaryRef)all[key], &result)) CGSizeMakeWithDictionaryRepresentation((CFDictionaryRef)all[key], &result.size);
    return result;
}

static void checkDrawing(void) {
    NSRect rect = NSMakeRect(10, 20, 200, 60);
    NSDictionary *(^widget)(NSString *) = ^(NSString *name) { return @{ @"QTUIWidgetKey": [@"QTUIWidget" stringByAppendingString:name] }; };
    NSDictionary *slider = @{ @"QTUIWidgetKey": @"QTUIWidgetSlider", @"QTUIValueKey": @0.25 };
    CHECK(isRect(measured(rect, widget(@"Background"), @"ContentBounds"), 13.3431458, 23.3431458, 193.3137085, 53.3137085));
    CHECK(isRect(measured(rect, widget(@"Button"), @"Extent"), 10, 19, 200, 61) && isRect(measured(rect, widget(@"Button"), @"MinimumSize"), 0, 0, 9, 9));
    CHECK(isRect(measured(rect, widget(@"PopUpBackground"), @"MinimumSize"), 0, 0, 23, 23));
    CHECK(isRect(measured(rect, widget(@"Container"), @"ContentBounds"), 11, 21, 198, 11) && isRect(measured(rect, widget(@"Container"), @"NaturalSize"), 0, 0, 0, 13));
    CHECK(isRect(measured(rect, slider, @"ThumbBounds"), 57.5, 22, 10, 10) && isRect(measured(rect, slider, @"TrackBounds"), 15, 24, 190, 6));
    CHECK(isRect(measured(rect, widget(@"Slider"), @"ThumbBounds"), -1, -1, -1, -1));
    CHECK(isRect(measured(rect, widget(@"SliderThumb"), @"Extent"), 104, 45, 12, 12));
    NSDictionary *sizes = @{ @"Play": @"{23, 23}", @"Pause": @"{21, 23}", @"Next": @"{29, 15}", @"Previous": @"{29, 15}", @"Forward": @"{26, 15}", @"Backward": @"{26, 15}", @"Stop": @"{16, 16}", @"End": @"{16, 16}",
                             @"Beginning": @"{16, 16}", @"Retreat30": @"{17, 17}", @"AudioVolumeOff": @"{15, 14}", @"AudioVolumeHigh": @"{15, 14}", @"EnterFullscreen": @"{16, 15}", @"ExitFullscreen": @"{16, 15}" };
    for (NSString *name in sizes) {
        NSDictionary *image = @{ @"QTUIWidgetKey": @"QTUIWidgetImage", @"QTUIValueKey": [NSString stringWithFormat:@"QTUIWidgetImageValue%@Glyph", name] };
        CHECK(NSEqualSizes(measured(rect, image, @"NaturalSize").size, NSSizeFromString(sizes[name])));
    }
    CHECK(QTUIHitTest(rect, NSMakePoint(60, 50), widget(@"Background")) == 1 && QTUIHitTest(rect, NSMakePoint(10, 20), widget(@"Background")) == -1);
    CHECK(QTUIHitTest(rect, NSMakePoint(110, 20.5), widget(@"Button")) == 0 && QTUIHitTest(rect, NSMakePoint(110, 50), widget(@"SliderThumb")) == 0);
    CHECK(QTUIHitTest(rect, NSMakePoint(11, 27), slider) == 3 && QTUIHitTest(rect, NSMakePoint(62, 27), slider) == 2 && QTUIHitTest(rect, NSMakePoint(100, 27), slider) == 4);

    // Something is drawn, where the extent says.
    for (NSDictionary *options in @[ widget(@"Background"), widget(@"PopUpBackground"), widget(@"Button"), widget(@"Container"), widget(@"SliderThumb"), slider,
                                     @{ @"QTUIWidgetKey": @"QTUIWidgetImage", @"QTUIValueKey": @"QTUIWidgetImageValuePlayGlyph" } ]) {
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        CGContextRef context = CGBitmapContextCreate(NULL, 220, 100, 8, 880, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        QTUIDraw(rect, context, options);
        const unsigned char *pixels = CGBitmapContextGetData(context);
        NSRect extent = NSInsetRect(measured(rect, options, @"Extent"), -3, -3);
        if (options.count == 2) extent = NSInsetRect(extent, 0, -3);
        int inside = 0, outside = 0;
        for (int y = 0; y < 100; y++) for (int x = 0; x < 220; x++)
            if (pixels[y * 880 + x * 4 + 3]) { if (NSPointInRect(NSMakePoint(x + 0.5, 99.5 - y), extent)) inside++; else outside++; }
        CHECK(inside > 0 && outside == 0);
        CGContextRelease(context);
        CGColorSpaceRelease(space);
    }
}

static NSEvent *mouse(NSEventType type, double x, NSWindow *window) {
    return [NSEvent mouseEventWithType:type location:NSMakePoint(x, 7) modifierFlags:0 timestamp:0 windowNumber:window.windowNumber context:nil eventNumber:0 clickCount:1 pressure:1];
}

@interface Target : NSObject
@property int actions;
@end
@implementation Target
- (void)act:(id)sender { self.actions++; }
@end

static void checkSlider(void) {
    NSRect frame = NSMakeRect(0, 0, 200, 20);
    NSControl<Undeclared> *slider = [[NSClassFromString(@"QTHUDSlider") alloc] initWithFrame:frame];
    NSActionCell<Undeclared> *cell = (id)slider.cell;
    CHECK([cell isMemberOfClass:NSClassFromString(@"QTHUDSliderCell")] && !cell.isContinuous && !cell.isBordered && slider.isEnabled && slider.acceptsFirstResponder);
    CHECK(slider.intrinsicContentSize.height == 10 && [cell cellSizeForBounds:frame].height == 10);
    cell.doubleValue = 5;
    CHECK(cell.doubleValue == 0);
    slider.maxValue = 10;
    double values[][2] = { { 4.5, 4.5 }, { 20, 10 }, { -3, 0 }, { NAN, 10 } };
    for (int i = 0; i < 4; i++) {
        cell.doubleValue = values[i][0];
        CHECK(cell.doubleValue == values[i][1]);
    }
    cell.stringValue = @"7.5x";
    CHECK([cell.objectValue isEqual:@7.5] && [cell.stringValue isEqual:@"7.5"] && cell.intValue == 7);
    cell.objectValue = nil;
    CHECK(cell.doubleValue == 0);
    CHECK(isRect([cell knobRectAtValue:5 withFrame:frame inView:slider], 95, 2, 10, 10) && isRect([cell mouseTrackingRectWithFrame:frame inView:slider], 5, 4, 190, 6));
    CHECK([cell pointAtValue:5 withFrame:frame inView:slider].x == 100 && isClose([cell valueAtPoint:NSMakePoint(-5, 10) withFrame:frame inView:slider], -0.526316));

    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 300, 100) styleMask:0 backing:NSBackingStoreBuffered defer:YES];
    window.releasedWhenClosed = NO;
    [window.contentView addSubview:slider];
    Target *target = [Target new];
    slider.target = target;
    slider.action = @selector(act:);
    slider.doubleValue = 5;
    [slider moveRight:nil];
    CHECK(isClose(slider.doubleValue, 5.909091) && target.actions == 1);
    [slider pageDown:nil];
    CHECK(slider.doubleValue == 0);
    [slider pageUp:nil];
    CHECK(slider.doubleValue == 10);

    // The knob is held where it was taken, and only a continuous slider follows it.
    for (int continuous = 0; continuous < 2; continuous++) {
        cell.continuous = continuous;
        cell.doubleValue = 5;
        CHECK([cell startTrackingAt:NSMakePoint(102, 7) inRect:frame ofView:slider] && cell.doubleValue == 5);
        CHECK([cell continueTracking:NSMakePoint(102, 7) at:NSMakePoint(122, 7) inRect:frame ofView:slider]);
        CHECK(isClose(cell.doubleValue, continuous ? 6.052632 : 5));
        [cell stopTracking:NSMakePoint(122, 7) at:NSMakePoint(140, 50) inRect:frame ofView:slider mouseIsUp:YES];
        CHECK(isClose(cell.doubleValue, 7));
        cell.doubleValue = 5;
        CHECK([cell startTrackingAt:NSMakePoint(30, 7) inRect:frame ofView:slider] && isClose(cell.doubleValue, continuous ? 1.315789 : 5));
        [cell stopTracking:NSMakePoint(30, 7) at:NSMakePoint(30, 7) inRect:frame ofView:slider mouseIsUp:NO];
    }
    cell.continuous = NO;
    cell.doubleValue = 5;
    target.actions = 0;
    [NSApp postEvent:mouse(NSEventTypeLeftMouseDragged, 60, window) atStart:NO];
    [NSApp postEvent:mouse(NSEventTypeLeftMouseUp, 80, window) atStart:NO];
    CHECK([cell trackMouse:mouse(NSEventTypeLeftMouseDown, 30, window) inRect:frame ofView:slider untilMouseUp:YES] && isClose(cell.doubleValue, 3.947368) && target.actions == 1);
    CHECK([cell hitTestForEvent:mouse(NSEventTypeLeftMouseDown, 30, window) inRect:frame ofView:slider] == (NSCellHitContentArea | NSCellHitTrackableArea));

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    CHECK([[cell accessibilityAttributeValue:NSAccessibilityRoleAttribute] isEqual:NSAccessibilitySliderRole] && [[cell accessibilityAttributeValue:NSAccessibilityMaxValueAttribute] isEqual:@10]);
    CHECK([[cell accessibilityAttributeValue:NSAccessibilityOrientationAttribute] isEqual:NSAccessibilityHorizontalOrientationValue]);
    [cell accessibilitySetValue:@7 forAttribute:NSAccessibilityValueAttribute];
    CHECK(cell.doubleValue == 7);
    [cell accessibilityPerformAction:NSAccessibilityDecrementAction];
    CHECK(isClose(cell.doubleValue, 6.090909));
    CHECK([cell.accessibilityActionNames isEqual:(@[ NSAccessibilityDecrementAction, NSAccessibilityIncrementAction ])]);
#pragma clang diagnostic pop

    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:cell requiringSecureCoding:NO error:NULL];
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    unarchiver.requiresSecureCoding = NO;
    for (NSCell<Undeclared> *other in @[ [cell copy], [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey] ])
        CHECK(isClose(other.doubleValue, 6.090909) && other.maxValue == 10 && [other class] == [cell class]);
}

static void checkTimeline(void) {
    NSRect frame = NSMakeRect(0, 0, 200, 20);
    NSControl<Undeclared> *timeline = [[NSClassFromString(@"QTHUDTimeline") alloc] initWithFrame:frame];
    NSCell<Undeclared> *cell = (id)timeline.cell;
    CHECK([cell isMemberOfClass:NSClassFromString(@"QTHUDTimelineCell")] && timeline.intrinsicContentSize.height == 13);
    timeline.timeRange = QTMakeTimeRange(QTMakeTime(600, 600), QTMakeTime(6000, 600));
    CHECK(cell.minValue == 1 && cell.maxValue == 11 && timeline.timeRange.duration.timeScale == 0);
    [cell setQTTimeValue:QTMakeTime(1500, 600)];
    CHECK(cell.doubleValue == 2.5);
    [cell setQTTimeValue:QTIndefiniteTime];
    CHECK(cell.doubleValue == 11);
    CHECK([cell timeAtPoint:NSMakePoint(50, 7) withFrame:frame inView:timeline].timeValue == 0);
    CHECK(isClose([cell pointAtTime:QTMakeTime(6, 1) withFrame:frame inView:timeline].x, 100));
    CHECK(isRect([cell knobRectAtValue:40 withFrame:frame inView:timeline], 192, 3, 8, 8) && isRect([cell mouseTrackingRectWithFrame:frame inView:timeline], 4, 2, 192, 10));
    cell.doubleValue = 5;
    [timeline moveLeft:nil];
    CHECK(cell.doubleValue == 4);
    [timeline pageUp:nil];
    CHECK(cell.doubleValue == 11);
    QTTimeRange range = QTMakeTimeRange(QTMakeTime(2, 1), QTMakeTime(1, 1));
    NSArray *ranges = @[ [NSValue valueWithBytes:&range objCType:@encode(QTTimeRange)] ];
    timeline.highlightedTimeRanges = ranges;
    @autoreleasepool {
        NSCell<Undeclared> *copy = [cell copy];
        CHECK([copy.highlightedTimeRanges isEqual:ranges] && copy.maxValue == 11);
    }
    CHECK([cell.highlightedTimeRanges isEqual:ranges]);
    CHECK([timeline.exposedBindings containsObject:@"timeRange"] && [cell.exposedBindings containsObject:@"highlightedTimeRanges"]);
}

static id<Undeclared> item(double low, double high, double shortest, double tallest) {
    id<Undeclared> item = NEW("QTHUDGroupViewItem");
    [item setMinSize:NSMakeSize(low, shortest)];
    [item setMaxSize:NSMakeSize(high, tallest)];
    [item setView:[[NSView alloc] initWithFrame:NSMakeRect(1, 2, 33, 11)]];
    return item;
}

static void checkGroup(void) {
    NSView<Undeclared> *group = [[NSClassFromString(@"QTHUDGroupView") alloc] initWithFrame:NSMakeRect(0, 0, 300, 30)];
    CHECK([[group items] count] == 0 && [group maxSize].height == INFINITY && [group minSize].height == -INFINITY);
    NSArray<id<Undeclared>> *items = @[ item(10, INFINITY, 0, INFINITY), item(20, 40, 0, INFINITY), item(30, 30, 5, 12) ];
    [group setItems:items];
    // The views are put in when it lays out.
    CHECK([group needsLayout] && [group subviews].count == 0 && [items[0] groupView] == group);
    CHECK(NSEqualSizes([group minSize], NSMakeSize(60, 5)) && NSEqualSizes([group maxSize], NSMakeSize(INFINITY, 12)));
    [group layoutIfNeeded];
    CHECK(![group needsLayout] && [group subviews].count == 3 && isRect([items[0] view].frame, 0, 0, 230, 30) && isRect([items[1] view].frame, 230, 0, 40, 30) && isRect([items[2] view].frame, 270, 9, 30, 12));
    [group setFrameSize:NSMakeSize(100, 30)];
    CHECK([group needsLayout] && isRect([group rectForItemAtIndex:0], 0, 0, 30, 30) && isRect([group rectForItemAtIndex:2], 0, 0, 30, 30));
    // It says where the first two are, whichever two are asked for.
    NSRect rects[2];
    [group getRects:rects forItemsAtIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(1, 2)]];
    CHECK(isRect(rects[0], 0, 0, 30, 30) && isRect(rects[1], 30, 0, 40, 30));
    [group layoutIfNeeded];
    [items[1] setHidden:YES];
    CHECK([group needsLayout] && [group minSize].width == 40 && [group subviews].count == 3);
    [group layoutIfNeeded];
    CHECK([group subviews].count == 2 && [items[1] view].superview == nil && ![items[1] view].isHidden);
    group.items = items;
    CHECK(![group needsLayout]);
    NSView *other = [[NSView alloc] initWithFrame:NSZeroRect];
    [group replaceSubview:[items[0] view] with:other];
    CHECK([items[0] view] == other && other.superview == group);

    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:group requiringSecureCoding:NO error:NULL];
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    unarchiver.requiresSecureCoding = NO;
    NSView<Undeclared> *read = [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey];
    CHECK([[read items] count] == 3 && [[read items][1] isHidden] && [[read items][2] maxSize].height == 12 && [[read items][0] groupView] == read);

    [group setItems:@[]];
    CHECK([group subviews].count == 0 && [items[0] groupView] == nil);
}

static void checkViews(void) {
    NSView<Undeclared> *background = [[NSClassFromString(@"QTHUDBackgroundView") alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)];
    CHECK([background contentBorderPosition] == 0.5 && [background backgroundStyle] == 0 && [background mouseDownCanMoveWindow] && ![background isOpaque]);
    [background setContentBorderPosition:0.25];
    CHECK([background QTHUD_backgroundTintForRect:NSMakeRect(0, 0, 200, 10)] == 2 && [background QTHUD_backgroundTintForRect:NSMakeRect(0, 80, 200, 10)] == 1);
    CHECK([background hitTest:NSMakePoint(50, 50)] == background && [background hitTest:NSZeroPoint] == nil);
    NSView<Undeclared> *container = [[NSClassFromString(@"QTHUDContainerView") alloc] initWithFrame:NSMakeRect(0, 0, 200, 13)];
    CHECK([container style] == 0 && [[container valueForKey:@"isLeftEdgeRounded"] boolValue]);
    [container setStyle:3];
    CHECK([container style] == 1);
    [container setStyle:2];
    CHECK([container style] == 0);

    NSView<Undeclared> *remote = [[NSClassFromString(@"QTHUDRemoteIndicatorView") alloc] initWithFrame:NSMakeRect(0, 0, 300, 100)];
    CHECK(isnan([remote duration]) && isnan([remote updateInterval]) && [[remote valueForKey:@"chapterName"] isEqual:@""]);
    [remote setRate:-4];
    CHECK([remote updateInterval] == -0.25);
    [remote setRate:0];
    CHECK([remote updateInterval] == INFINITY && [remote valueClassForBinding:@"rate"] == NSNumber.class && [[remote exposedBindings] containsObject:@"chapterName"]);

    NSButton *button = [[NSClassFromString(@"QTHUDButton") alloc] initWithFrame:NSMakeRect(0, 0, 80, 24)];
    CHECK([button.cell isMemberOfClass:NSClassFromString(@"QTHUDButtonCell")] && [button.cell highlightsBy] == NSPushInCellMask && [button.cell showsStateBy] == 0);
    CHECK([[button.cell attributedTitle] attribute:NSShadowAttributeName atIndex:0 effectiveRange:NULL] != nil);
    button.title = @"";
    CHECK(isClose(button.cell.cellSize.width, 4.343146) && isClose(button.cell.cellSize.height, 4.343146));
    button.title = @"Go";
    CHECK(isClose(button.cell.cellSize.width, 26.343146) && isClose(button.cell.cellSize.height, 20.343146));
    NSPopUpButton *popUp = [[NSClassFromString(@"QTHUDPopUpButton") alloc] initWithFrame:NSMakeRect(0, 0, 80, 24)];
    CHECK([popUp.cell isMemberOfClass:NSClassFromString(@"QTHUDPopUpButtonCell")] && !popUp.cell.isOpaque);

    // Drawing each into a picture works.
    for (NSView *view in @[ background, container, remote, button, popUp ])
        [view cacheDisplayInRect:view.bounds toBitmapImageRep:[view bitmapImageRepForCachingDisplayInRect:view.bounds]];
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        checkFunctions();
        checkFormatter();
        checkNothing();
        checkDrawing();
        checkSlider();
        checkTimeline();
        checkGroup();
        checkViews();
        if (failures) return 1;
        puts("QTKit undeclared: all checks passed");
    }
    return 0;
}
