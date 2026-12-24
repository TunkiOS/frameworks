// Tests of MediaAccessibility through its public interface. They hold for the system's framework too: compiled with SYSTEM
// defined, the program tests that, and leaves out what would change the settings of the Mac it runs on or what the
// system does and this framework doesn't. What was observed is of macOS 27.0.
#import <CoreGraphics/CoreGraphics.h>
#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurface.h>
#import <ImageIO/ImageIO.h>
#import <MediaAccessibility/MediaAccessibility.h>

// What the tests themselves call of other frameworks.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"\n.linker_option \"-framework\", \"CoreText\"\n"
        ".linker_option \"-framework\", \"ImageIO\"\n.linker_option \"-framework\", \"IOSurface\"");

static int checks, failures;
#define CHECK(condition) \
    do { \
        checks++; \
        if (!(condition)) failures++, fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
    } while (0)

static const MACaptionAppearanceBehavior Unset = 77;
static const MACaptionAppearanceDomain System = kMACaptionAppearanceDomainDefault, User = kMACaptionAppearanceDomainUser;

/// Whether a color is opaque device RGB with these parts.
static BOOL IsColor(CGColorRef color, CGFloat red, CGFloat green, CGFloat blue) {
    const CGFloat *parts = CGColorGetComponents(color);
    BOOL same = CGColorGetNumberOfComponents(color) == 4 && parts[0] == red && parts[1] == green && parts[2] == blue && parts[3] == 1
        && CGColorSpaceGetModel(CGColorGetColorSpace(color)) == kCGColorSpaceModelRGB;
    CFRelease(color);
    return same;
}

static NSDictionary *Font(MACaptionAppearanceDomain domain, MACaptionAppearanceBehavior *behavior, NSInteger style) {
    CTFontDescriptorRef descriptor = MACaptionAppearanceCopyFontDescriptorForStyle(domain, behavior, style);
    NSDictionary *attributes = CFBridgingRelease(CTFontDescriptorCopyAttributes(descriptor));
    CFRelease(descriptor);
    return attributes;
}

static NSString *FaceName(MACaptionAppearanceDomain domain, NSInteger style) {
    return Font(domain, NULL, style)[(id)kCTFontNameAttribute];
}

// The system's own style: every value is to be used as it is.
static void TestSystemDomain(void) {
    MACaptionAppearanceBehavior behavior = Unset;
    CHECK(IsColor(MACaptionAppearanceCopyForegroundColor(System, &behavior), 1, 1, 1) && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(IsColor(MACaptionAppearanceCopyBackgroundColor(System, &behavior), 0, 0, 0) && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(IsColor(MACaptionAppearanceCopyWindowColor(System, &behavior), 0, 0, 0) && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(MACaptionAppearanceGetForegroundOpacity(System, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(MACaptionAppearanceGetBackgroundOpacity(System, &behavior) == 0 && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(MACaptionAppearanceGetWindowOpacity(System, &behavior) == 0.5 && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(MACaptionAppearanceGetWindowRoundedCornerRadius(System, &behavior) == 8 && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(MACaptionAppearanceGetRelativeCharacterSize(System, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseValue);
    behavior = Unset;
    CHECK(MACaptionAppearanceGetTextEdgeStyle(System, &behavior) == kMACaptionAppearanceTextEdgeStyleNone
          && behavior == kMACaptionAppearanceBehaviorUseValue);
    CHECK(!MACaptionAppearanceIsCustomized(System));
    // Nowhere to say the behavior is fine too.
    CHECK(MACaptionAppearanceGetWindowOpacity(System, NULL) == 0.5);
    CHECK(IsColor(MACaptionAppearanceCopyForegroundColor(System, NULL), 1, 1, 1));
}

static void TestSystemFonts(void) {
    NSArray *names = @[@".AppleSystemUIFontMedium", @".AppleSystemUIFontMonospaced-Regular", @"IowanOldStyle-Bold", @"Menlo-Bold",
                       @"TrebuchetMS-Bold", @"AvenirNext-Medium", @".SavoyeLetPlainCC", @"Copperplate-Bold"];
    for (NSInteger style = 0; style < 8; style++) {
        MACaptionAppearanceBehavior behavior = Unset;
        NSDictionary *attributes = Font(System, &behavior, style);
        CHECK([attributes[(id)kCTFontNameAttribute] isEqual:names[style]]);
        CHECK([attributes[@"MACaptionFontAttributeStrokeWidth"] isEqual:@0]);
        CHECK(behavior == kMACaptionAppearanceBehaviorUseValue);
        // Only the system's monospaced face also says what it is used for.
        CHECK(attributes.count == (style == kMACaptionAppearanceFontStyleMonospacedWithSerif ? 3 : 2));
    }
    CHECK([Font(System, NULL, kMACaptionAppearanceFontStyleMonospacedWithSerif)[@"NSCTFontUIUsageAttribute"]
        isEqual:@"CTFontSystemUIMonospacedRegular"]);
    // A kind of font there is none of is the system font.
    for (NSNumber *style in @[@-1, @8]) {
        MACaptionAppearanceBehavior behavior = Unset;
        CHECK([Font(System, &behavior, style.integerValue)[(id)kCTFontNameAttribute] isEqual:@".AppleSystemUIFont"]);
        CHECK(behavior == kMACaptionAppearanceBehaviorUseValue);
    }
}

static void TestProfileList(void) {
    NSArray *identifiers = CFBridgingRelease(MACaptionAppearanceCopyProfileIDs());
    NSArray *system = @[@"MACaptionProfile-Classic", @"MACaptionProfile-LargeText", @"MACaptionProfile-OutlineText",
                        @"MACaptionProfile-Default"];
    NSArray *names = @[@"Classic", @"Large Text", @"Outline Text", @"Transparent Background"];
    for (NSUInteger index = 0; index < system.count; index++) {
        CHECK([identifiers containsObject:system[index]]);
        NSString *name = CFBridgingRelease(MACaptionAppearanceCopyProfileName((__bridge CFStringRef)system[index]));
        CHECK([name isEqual:names[index]]);
    }
    CHECK(MACaptionAppearanceCopyProfileName(CFSTR("no.such.profile")) == NULL);
    NSString *active = CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID());
    CHECK(active.length > 0);
}

// Each of the system's profiles, read in a block that puts it in use.
static void TestProfiles(void) {
    __block int ran = 0;
    MACaptionAppearanceExecuteBlockForProfileID(CFSTR("MACaptionProfile-Default"), ^{
        ran++;
        MACaptionAppearanceBehavior behavior = Unset;
        CHECK([CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID()) isEqual:@"MACaptionProfile-Default"]);
        CHECK(IsColor(MACaptionAppearanceCopyForegroundColor(User, &behavior), 1, 1, 1) && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(IsColor(MACaptionAppearanceCopyBackgroundColor(User, &behavior), 0, 0, 0) && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(IsColor(MACaptionAppearanceCopyWindowColor(User, &behavior), 0, 0, 0) && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetForegroundOpacity(User, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetBackgroundOpacity(User, &behavior) == 0 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowOpacity(User, &behavior) == 0.5 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowRoundedCornerRadius(User, &behavior) == 8 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetTextEdgeStyle(User, &behavior) == kMACaptionAppearanceTextEdgeStyleNone
              && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK([Font(User, &behavior, 0)[(id)kCTFontNameAttribute] isEqual:@".AppleSystemUIFontMedium"]
              && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK([Font(User, &behavior, 8)[(id)kCTFontNameAttribute] isEqual:@".AppleSystemUIFont"] && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(!MACaptionAppearanceIsCustomized(User));
        // A domain with a number of its own is answered as the user's.
        CHECK(MACaptionAppearanceGetRelativeCharacterSize((MACaptionAppearanceDomain)3, &behavior) == 1
              && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
    });
    MACaptionAppearanceExecuteBlockForProfileID(CFSTR("MACaptionProfile-Classic"), ^{
        ran++;
        MACaptionAppearanceBehavior behavior = Unset;
        CHECK([CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID()) isEqual:@"MACaptionProfile-Classic"]);
        CHECK(IsColor(MACaptionAppearanceCopyBackgroundColor(User, &behavior), 0, 0, 0) && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetBackgroundOpacity(User, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetWindowOpacity(User, &behavior) == 0 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowRoundedCornerRadius(User, &behavior) == 0);
        for (NSInteger style = 0; style < 8; style++) CHECK([FaceName(User, style) isEqual:@".AppleSystemUIFontMonospaced-Regular"]);
        // The system's own style is not the profile's.
        CHECK(MACaptionAppearanceGetBackgroundOpacity(System, &behavior) == 0 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK([FaceName(System, 2) isEqual:@"IowanOldStyle-Bold"]);
    });
    MACaptionAppearanceExecuteBlockForProfileID(CFSTR("MACaptionProfile-LargeText"), ^{
        ran++;
        MACaptionAppearanceBehavior behavior = Unset;
        CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, &behavior) == 1.5 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowRoundedCornerRadius(User, &behavior) == 10 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowOpacity(User, &behavior) == 0.5);
        CHECK([FaceName(User, 0) isEqual:@".AppleSystemUIFont"]);
        CHECK([FaceName(User, 3) isEqual:@"Menlo-Bold"]);
        CHECK(MACaptionAppearanceGetRelativeCharacterSize(System, &behavior) == 1);
    });
    MACaptionAppearanceExecuteBlockForProfileID(CFSTR("MACaptionProfile-OutlineText"), ^{
        ran++;
        MACaptionAppearanceBehavior behavior = Unset;
        CHECK(MACaptionAppearanceGetTextEdgeStyle(User, &behavior) == kMACaptionAppearanceTextEdgeStyleUniform
              && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, &behavior) == 1.5 && behavior == kMACaptionAppearanceBehaviorUseContentIfAvailable);
        CHECK(MACaptionAppearanceGetWindowOpacity(User, &behavior) == 0);
        CHECK(MACaptionAppearanceGetWindowRoundedCornerRadius(User, &behavior) == 10);
        for (NSInteger style = 0; style < 8; style++) CHECK([Font(User, NULL, style)[@"MACaptionFontAttributeStrokeWidth"] isEqual:@3]);
        CHECK([FaceName(User, 0) isEqual:@".AppleSystemUIFont"]);
    });
    CHECK(ran == 4);
}

// An identifier no profile has is a bare style, not the default one.
static void TestUnknownProfile(void) {
    __block BOOL ran = NO;
    NSString *before = CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID());
    MACaptionAppearanceExecuteBlockForProfileID(CFSTR("no.such.profile"), ^{
        ran = YES;
        MACaptionAppearanceBehavior behavior = Unset;
        CHECK([CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID()) isEqual:@"no.such.profile"]);
        CHECK(MACaptionAppearanceIsCustomized(User));
        CHECK(MACaptionAppearanceGetBackgroundOpacity(User, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowOpacity(User, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetWindowRoundedCornerRadius(User, &behavior) == 0);
        CHECK(MACaptionAppearanceGetTextEdgeStyle(User, &behavior) == kMACaptionAppearanceTextEdgeStyleUndefined
              && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, &behavior) == 1 && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(IsColor(MACaptionAppearanceCopyForegroundColor(User, &behavior), 1, 1, 1) && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK([Font(User, &behavior, 0)[(id)kCTFontNameAttribute] isEqual:@".AppleSystemUIFontMedium"] && behavior == kMACaptionAppearanceBehaviorUseValue);
        CHECK(!MACaptionAppearanceIsCustomized(System));
    });
    CHECK(ran);
    // The profile in use before is in use again.
    CHECK([CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID()) isEqual:before]);
}

static void TestLists(void) {
    NSArray *languages = CFBridgingRelease(MACaptionAppearanceCopySelectedLanguages(User));
    CHECK([languages isKindOfClass:NSArray.class]);
    NSArray *captioning = CFBridgingRelease(MACaptionAppearanceCopyPreferredCaptioningMediaCharacteristics(System));
    CHECK([captioning isKindOfClass:NSArray.class]);
    NSArray *audible = CFBridgingRelease(MAAudibleMediaCopyPreferredCharacteristics());
    CHECK([audible isKindOfClass:NSArray.class]);
    MACaptionAppearanceDidDisplayCaptions((__bridge CFArrayRef)@[@"A line", [[NSAttributedString alloc] initWithString:@"Another"]]);
    CHECK(MACaptionAppearanceGetDisplayType(System) == kMACaptionAppearanceDisplayTypeForcedOnly);
}

static void TestConstants(void) {
    CHECK([(__bridge NSString *)kMACaptionAppearanceSettingsChangedNotification isEqual:@"com.apple.mediaaccessibility.captionAppearanceSettingsChanged"]);
    CHECK([(__bridge NSString *)kMAAudibleMediaSettingsChangedNotification isEqual:@"com.apple.mediaaccessibility.audibleMediaSettingsChanged"]);
    CHECK([(__bridge NSString *)MAMediaCharacteristicDescribesVideoForAccessibility isEqual:@"public.accessibility.describes-video"]);
    CHECK([(__bridge NSString *)MAMediaCharacteristicDescribesMusicAndSoundForAccessibility isEqual:@"public.accessibility.describes-music-and-sound"]);
    CHECK([(__bridge NSString *)MAMediaCharacteristicTranscribesSpokenDialogForAccessibility isEqual:@"public.accessibility.transcribes-spoken-dialog"]);
    CHECK([CFBridgingRelease(MAImageCaptioningCopyMetadataTagPath()) isEqual:@"Iptc4xmpExt:ArtworkContentDescription"]);
}

/// A small JPEG file in the temporary folder.
static NSURL *MakePicture(NSString *name) {
    NSURL *url = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:name]];
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 4, 4, 8, 16, space, (CGBitmapInfo)kCGImageAlphaNoneSkipLast);
    CGContextSetRGBFillColor(context, 0.2, 0.4, 0.6, 1);
    CGContextFillRect(context, CGRectMake(0, 0, 4, 4));
    CGImageRef image = CGBitmapContextCreateImage(context);
    CGImageDestinationRef destination = CGImageDestinationCreateWithURL((__bridge CFURLRef)url, CFSTR("public.jpeg"), 1, NULL);
    CGImageDestinationAddImage(destination, image, NULL);
    CGImageDestinationFinalize(destination);
    CFRelease(destination);
    CGImageRelease(image);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    return url;
}

static void TestImageCaptions(void) {
    NSURL *url = MakePicture(@"media-accessibility-test.jpg");
    CFErrorRef error = NULL;
    CHECK(MAImageCaptioningCopyCaption((__bridge CFURLRef)url, &error) == NULL && error == NULL);
    CHECK(MAImageCaptioningSetCaption((__bridge CFURLRef)url, CFSTR("A blue square"), &error) && error == NULL);
    NSString *caption = CFBridgingRelease(MAImageCaptioningCopyCaption((__bridge CFURLRef)url, &error));
    CHECK([caption isEqual:@"A blue square"] && error == NULL);

    // The caption is a tag of the file's own metadata, and the file is still the picture.
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
    CGImageMetadataRef metadata = CGImageSourceCopyMetadataAtIndex(source, 0, NULL);
    NSString *tag = metadata ? CFBridgingRelease(CGImageMetadataCopyStringValueWithPath(metadata, NULL, CFSTR("Iptc4xmpExt:ArtworkContentDescription"))) : nil;
    CHECK([tag isEqual:@"A blue square"]);
    CGImageRef image = CGImageSourceCreateImageAtIndex(source, 0, NULL);
    CHECK(image && CGImageGetWidth(image) == 4 && CGImageGetHeight(image) == 4);
    CGImageRelease(image);
    if (metadata) CFRelease(metadata);
    CFRelease(source);

    CHECK(MAImageCaptioningSetCaption((__bridge CFURLRef)url, CFSTR("Another"), NULL));
    CHECK([CFBridgingRelease(MAImageCaptioningCopyCaption((__bridge CFURLRef)url, NULL)) isEqual:@"Another"]);
    CHECK(MAImageCaptioningSetCaption((__bridge CFURLRef)url, NULL, &error) && error == NULL);
    CHECK(MAImageCaptioningCopyCaption((__bridge CFURLRef)url, &error) == NULL && error == NULL);
    [NSFileManager.defaultManager removeItemAtURL:url error:NULL];

    // Nothing at the address.
    NSURL *missing = [NSURL fileURLWithPath:@"/nonexistent-media-accessibility/picture.jpg"];
    CHECK(MAImageCaptioningCopyCaption((__bridge CFURLRef)missing, &error) == NULL);
    NSError *failure = CFBridgingRelease(error);
    CHECK([failure.domain isEqual:@"com.apple.media.accessibility"] && failure.code == 0);
    CHECK([failure.userInfo[@"NSDescription"] isEqual:@"Invalid url: file:///nonexistent-media-accessibility/picture.jpg"]);
    error = NULL;
    CHECK(!MAImageCaptioningSetCaption((__bridge CFURLRef)missing, CFSTR("A caption"), &error));
    failure = CFBridgingRelease(error);
    CHECK([failure.domain isEqual:@"com.apple.media.accessibility"] && failure.code == 0);
    CHECK(MAImageCaptioningCopyCaption((__bridge CFURLRef)missing, NULL) == NULL);
    CHECK(!MAImageCaptioningSetCaption((__bridge CFURLRef)missing, CFSTR("A caption"), NULL));

    // A file that is no picture has no caption, and can't be given one.
    NSURL *text = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:@"media-accessibility-test.txt"]];
    [@"Not a picture" writeToURL:text atomically:YES encoding:NSUTF8StringEncoding error:NULL];
    error = NULL;
    CHECK(MAImageCaptioningCopyCaption((__bridge CFURLRef)text, &error) == NULL && error == NULL);
    CHECK(!MAImageCaptioningSetCaption((__bridge CFURLRef)text, CFSTR("A caption"), &error));
    failure = CFBridgingRelease(error);
    CHECK([failure.domain isEqual:@"com.apple.media.accessibility"] && failure.code == 0);
    CHECK([failure.userInfo[@"NSDescription"] isEqual:@"Could not create image destination"]);
    CHECK([[NSString stringWithContentsOfURL:text encoding:NSUTF8StringEncoding error:NULL] isEqual:@"Not a picture"]);
    [NSFileManager.defaultManager removeItemAtURL:text error:NULL];
}

static void TestClasses(void) {
    MAFlashingLightsProcessorResult *result = [MAFlashingLightsProcessorResult new];
    CHECK(!result.surfaceProcessed && result.mitigationLevel == 0 && result.intensityLevel == 0);
    CHECK([MAFlashingLightsProcessor new] != nil);
    CHECK([MAFlashingLightsProcessor instancesRespondToSelector:@selector(canProcessSurface:)]);
    CHECK([MAFlashingLightsProcessor instancesRespondToSelector:@selector(processSurface:outSurface:timestamp:options:)]);
    MAMusicHapticsManager *manager = MAMusicHapticsManager.sharedManager;
    CHECK(manager != nil && manager == MAMusicHapticsManager.sharedManager);
    CHECK(!manager.isActive);
    CHECK([manager respondsToSelector:@selector(addStatusObserver:)] && [manager respondsToSelector:@selector(removeStatusObserver:)]);
    CHECK([(__bridge NSString *)kMADimFlashingLightsChangedNotification isEqual:@"com.apple.accessibility.dim.flashing.lights.mitigation"]);
    CHECK([MAMusicHapticsManagerActiveStatusDidChangeNotification isEqual:@"com.apple.accessibility.haptic.music.status.changed"]);
}

#ifndef SYSTEM
// What this framework keeps for the process, and the system keeps for the Mac: nothing here is tried on the system.
static void TestChoices(void) {
    CHECK(MACaptionAppearanceGetDisplayType(User) == kMACaptionAppearanceDisplayTypeForcedOnly);
    MACaptionAppearanceSetDisplayType(User, kMACaptionAppearanceDisplayTypeAlwaysOn);
    CHECK(MACaptionAppearanceGetDisplayType(User) == kMACaptionAppearanceDisplayTypeAlwaysOn);
    CHECK(MACaptionAppearanceGetDisplayType(System) == kMACaptionAppearanceDisplayTypeForcedOnly);
    MACaptionAppearanceSetDisplayType(User, (MACaptionAppearanceDisplayType)9);
    CHECK(MACaptionAppearanceGetDisplayType(User) == kMACaptionAppearanceDisplayTypeAlwaysOn);
    MACaptionAppearanceSetDisplayType(User, kMACaptionAppearanceDisplayTypeForcedOnly);

    CHECK([CFBridgingRelease(MACaptionAppearanceCopySelectedLanguages(User)) count] == 0);
    CHECK(MACaptionAppearanceAddSelectedLanguage(User, CFSTR("en")));
    CHECK(MACaptionAppearanceAddSelectedLanguage(User, CFSTR("es-419")));
    CHECK(MACaptionAppearanceAddSelectedLanguage(User, CFSTR("en")));
    CHECK(!MACaptionAppearanceAddSelectedLanguage(User, CFSTR("not a language")));
    CHECK(!MACaptionAppearanceAddSelectedLanguage(User, CFSTR("")));
    NSArray *languages = CFBridgingRelease(MACaptionAppearanceCopySelectedLanguages(User));
    CHECK([languages isEqual:(@[@"en", @"es-419"])]);
    CHECK([CFBridgingRelease(MACaptionAppearanceCopySelectedLanguages(System)) count] == 0);

    CHECK([CFBridgingRelease(MACaptionAppearanceCopyProfileIDs()) count] == 4);
    CHECK([CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID()) isEqual:@"MACaptionProfile-Default"]);
    MACaptionAppearanceSetActiveProfileID(CFSTR("MACaptionProfile-LargeText"));
    CHECK([CFBridgingRelease(MACaptionAppearanceCopyActiveProfileID()) isEqual:@"MACaptionProfile-LargeText"]);
    CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, NULL) == 1.5);
    CHECK(MACaptionAppearanceGetRelativeCharacterSize(System, NULL) == 1);
    MACaptionAppearanceExecuteBlockForProfileID(CFSTR("MACaptionProfile-Classic"), ^{
        CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, NULL) == 1);
    });
    CHECK(MACaptionAppearanceGetRelativeCharacterSize(User, NULL) == 1.5);
    MACaptionAppearanceSetActiveProfileID(CFSTR("MACaptionProfile-Default"));

    CHECK([CFBridgingRelease(MACaptionAppearanceCopyPreferredCaptioningMediaCharacteristics(User)) count] == 0);
    CHECK([CFBridgingRelease(MAAudibleMediaCopyPreferredCharacteristics()) count] == 0);
    CHECK(!MADimFlashingLightsEnabled());
}

// Nothing dims flashing lights or plays music as haptics here.
static void TestUnavailable(void) {
    NSDictionary *properties = @{(id)kIOSurfaceWidth: @16, (id)kIOSurfaceHeight: @16, (id)kIOSurfaceBytesPerElement: @4,
                                 (id)kIOSurfacePixelFormat: @((uint32_t)'BGRA')};
    IOSurfaceRef input = IOSurfaceCreate((__bridge CFDictionaryRef)properties), output = IOSurfaceCreate((__bridge CFDictionaryRef)properties);
    MAFlashingLightsProcessor *processor = [MAFlashingLightsProcessor new];
    CHECK(![processor canProcessSurface:input]);
    MAFlashingLightsProcessorResult *result = [processor processSurface:input outSurface:output timestamp:0 options:nil];
    CHECK(result != nil && !result.surfaceProcessed && result.mitigationLevel == 0 && result.intensityLevel == 0);
    CFRelease(input);
    CFRelease(output);

    MAMusicHapticsManager *manager = MAMusicHapticsManager.sharedManager;
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    __block BOOL available = YES;
    [manager checkHapticTrackAvailabilityForMediaMatchingCode:@"USXXX0000001" completionHandler:^(BOOL answer) {
        available = answer;
        dispatch_semaphore_signal(done);
    }];
    CHECK(dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0 && !available);
    [manager checkHapticTrackAvailabilityForMediaMatchingCode:@"USXXX0000001" completionHandler:nil];
    id<NSCopying> token = [manager addStatusObserver:^(NSString *code, BOOL active) {}];
    CHECK(token != nil);
    [manager removeStatusObserver:token];
}
#endif

int main(void) {
    @autoreleasepool {
        TestSystemDomain();
        TestSystemFonts();
        TestProfileList();
        TestProfiles();
        TestUnknownProfile();
        TestLists();
        TestConstants();
        TestImageCaptions();
        TestClasses();
#ifndef SYSTEM
        TestChoices();
        TestUnavailable();
#endif
    }
    printf("%d checks, %d failures\n", checks, failures);
    return failures != 0;
}
