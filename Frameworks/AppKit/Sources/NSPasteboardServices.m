#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static NSString *const TypedFilenamesPrefix = @"NSTypedFilenamesPboardType:";
static NSString *const TypedFileContentsPrefix = @"NXTypedFileContentsPboardType:";

// MARK: File type functions

// QUIRK: the name keeps the whole file type, an extension, an identifier or
// a quoted file type code, and an empty type gives nil (macOS 27.0.1).
// Pinned by PasteboardServicesTests.
NSPasteboardType _Nullable NSCreateFilenamePboardType(NSString *fileType) {
    if (fileType.length == 0) return nil;
    return [TypedFilenamesPrefix stringByAppendingString:fileType];
}

// QUIRK: a typed file name or file contents type with nothing after the
// colon gives an empty string, not nil (macOS 27.0.1). Pinned by
// PasteboardServicesTests.
NSString *_Nullable NSGetFileType(NSPasteboardType pboardType) {
    for (NSString *prefix in @[TypedFilenamesPrefix, TypedFileContentsPrefix]) {
        if ([pboardType hasPrefix:prefix]) return [pboardType substringFromIndex:prefix.length];
    }
    return nil;
}

NSArray<NSString *> *_Nullable NSGetFileTypes(NSArray<NSPasteboardType> *pboardTypes) {
    NSMutableOrderedSet<NSString *> *types = [NSMutableOrderedSet orderedSet];
    for (NSPasteboardType type in pboardTypes) {
        NSString *fileType = NSGetFileType(type);
        if (fileType != nil) [types addObject:fileType];
    }
    if (types.count == 0) return nil;
    return [types.array sortedArrayUsingSelector:@selector(compare:)];
}

// MARK: Pattern detection

@interface NSPasteboardItem (AppKitPasteboardEntry)
@property (readonly) BOOL _appKitIsOnPasteboard;
@end

/// The error a detection answers when it cannot look.
static NSError *DetectionError(NSString *description) {
    return [NSError errorWithDomain:NSCocoaErrorDomain code:67587 userInfo:@{NSDebugDescriptionErrorKey: description}];
}

/// What the data detector finds in the text, by the pattern each finding stands for.
static NSDictionary<NSPasteboardDetectionPattern, NSArray *> *DetectorFindings(NSString *text) {
    NSTextCheckingTypes kinds = NSTextCheckingTypeLink | NSTextCheckingTypePhoneNumber | NSTextCheckingTypeAddress
        | NSTextCheckingTypeDate | NSTextCheckingTypeTransitInformation;
    NSDataDetector *detector = [NSDataDetector dataDetectorWithTypes:kinds error:NULL];
    NSMutableDictionary<NSPasteboardDetectionPattern, NSMutableArray *> *found = [NSMutableDictionary dictionary];
    [detector enumerateMatchesInString:text options:0 range:NSMakeRange(0, text.length) usingBlock:^(NSTextCheckingResult *result, NSMatchingFlags flags, BOOL *stop) {
        NSPasteboardDetectionPattern pattern = nil;
        switch (result.resultType) {
        case NSTextCheckingTypeLink:
            pattern = [result.URL.scheme isEqualToString:@"mailto"] ? NSPasteboardDetectionPatternEmailAddress : NSPasteboardDetectionPatternLink;
            break;
        case NSTextCheckingTypePhoneNumber: pattern = NSPasteboardDetectionPatternPhoneNumber; break;
        case NSTextCheckingTypeAddress: pattern = NSPasteboardDetectionPatternPostalAddress; break;
        case NSTextCheckingTypeDate: pattern = NSPasteboardDetectionPatternCalendarEvent; break;
        case NSTextCheckingTypeTransitInformation: pattern = NSPasteboardDetectionPatternFlightNumber; break;
        default: break;
        }
        if (pattern == nil) return;
        if (found[pattern] == nil) found[pattern] = [NSMutableArray array];
        [found[pattern] addObject:result];
    }];
    return found;
}

/// Whether the whole text is one web link.
static BOOL IsProbableWebURL(NSString *text, NSDictionary<NSPasteboardDetectionPattern, NSArray *> *findings) {
    for (NSTextCheckingResult *link in findings[NSPasteboardDetectionPatternLink]) {
        if (link.range.location == 0 && link.range.length == text.length) return YES;
    }
    return NO;
}

/// The number the whole text is, or nil.
static NSNumber *_Nullable NumberValue(NSString *text) {
    NSScanner *scanner = [NSScanner scannerWithString:text];
    scanner.charactersToBeSkipped = nil;
    double value = 0;
    return [scanner scanDouble:&value] && scanner.isAtEnd ? @(value) : nil;
}

// QUIRK: a web address on its own is a probable web URL and any other text a
// probable web search; the value of either is the text, that of a number
// the number, and the values of the data detector's patterns are lists of
// what it found
// (macOS 27.0.1, detecting in pasteboards holding URLs, words, numbers, phone
// numbers and mail addresses). Pinned by PasteboardServicesTests.
static NSDictionary<NSPasteboardDetectionPattern, id> *DetectValues(NSString *_Nullable text, NSSet<NSPasteboardDetectionPattern> *patterns) {
    NSMutableDictionary<NSPasteboardDetectionPattern, id> *values = [NSMutableDictionary dictionary];
    NSString *trimmed = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (trimmed.length == 0) return values;
    NSDictionary<NSPasteboardDetectionPattern, NSArray *> *findings = DetectorFindings(trimmed);
    BOOL webURL = IsProbableWebURL(trimmed, findings);
    if ([patterns containsObject:NSPasteboardDetectionPatternProbableWebURL] && webURL) values[NSPasteboardDetectionPatternProbableWebURL] = trimmed;
    if ([patterns containsObject:NSPasteboardDetectionPatternProbableWebSearch] && !webURL) values[NSPasteboardDetectionPatternProbableWebSearch] = trimmed;
    if ([patterns containsObject:NSPasteboardDetectionPatternNumber]) values[NSPasteboardDetectionPatternNumber] = NumberValue(trimmed);
    for (NSPasteboardDetectionPattern pattern in findings) {
        if ([patterns containsObject:pattern]) values[pattern] = findings[pattern];
    }
    return values;
}

/// Runs the detection off the main queue when there is text to look at, at once when there is none.
static void Detect(NSString *_Nullable text, void (^work)(void)) {
    if (text.length == 0) {
        work();
        return;
    }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), work);
}

static void DetectPatterns(NSString *_Nullable text, NSSet<NSPasteboardDetectionPattern> *patterns, void (^handler)(NSSet<NSPasteboardDetectionPattern> *_Nullable, NSError *_Nullable)) {
    Detect(text, ^{ handler([NSSet setWithArray:DetectValues(text, patterns).allKeys], nil); });
}

static void DetectPatternValues(NSString *_Nullable text, NSSet<NSPasteboardDetectionPattern> *patterns, void (^handler)(NSDictionary<NSPasteboardDetectionPattern, id> *_Nullable, NSError *_Nullable)) {
    Detect(text, ^{ handler(DetectValues(text, patterns), nil); });
}

// QUIRK: no metadata is found for text: an item with text answers error
// 67587, an empty pasteboard an empty dictionary (macOS 27.0.1). Pinned by
// PasteboardServicesTests.
static void DetectMetadata(NSString *_Nullable text, void (^handler)(NSDictionary<NSPasteboardMetadataType, id> *_Nullable, NSError *_Nullable)) {
    Detect(text, ^{
        if (text.length == 0) handler(@{}, nil);
        else handler(@{}, DetectionError(@"Pasteboard content detection failed."));
    });
}

// MARK: Pasteboards

@implementation NSPasteboard (NSPasteboardServices)

// QUIRK: reading is always allowed (macOS 27.0.1, the general and a unique
// pasteboard). Pinned by PasteboardServicesTests.
- (NSPasteboardAccessBehavior)accessBehavior {
    return NSPasteboardAccessBehaviorAlwaysAllow;
}

/// The text of the first item.
- (nullable NSString *)_appKitDetectionText {
    return [self.pasteboardItems.firstObject stringForType:NSPasteboardTypeString];
}

- (void)detectPatternsForPatterns:(NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(void (^)(NSSet<NSPasteboardDetectionPattern> *_Nullable, NSError *_Nullable))completionHandler {
    DetectPatterns([self _appKitDetectionText], patterns, completionHandler);
}

- (void)detectValuesForPatterns:(NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(void (^)(NSDictionary<NSPasteboardDetectionPattern, id> *_Nullable, NSError *_Nullable))completionHandler {
    DetectPatternValues([self _appKitDetectionText], patterns, completionHandler);
}

- (void)detectMetadataForTypes:(NSSet<NSPasteboardMetadataType> *)types completionHandler:(void (^)(NSDictionary<NSPasteboardMetadataType, id> *_Nullable, NSError *_Nullable))completionHandler {
    DetectMetadata([self _appKitDetectionText], completionHandler);
}

// QUIRK: no filter services are found: each type filters only to itself
// (macOS 27.0.1, asking for text, image and file URL types). Pinned by
// PasteboardServicesTests.
+ (NSArray<NSPasteboardType> *)typesFilterableTo:(NSPasteboardType)type {
    return @[type];
}

+ (NSPasteboard *)pasteboardByFilteringFile:(NSString *)filename {
    NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
    NSPasteboardType type = NSCreateFilenamePboardType(filename.pathExtension) ?: NSFilenamesPboardType;
    [pasteboard declareTypes:@[type] owner:nil];
    [pasteboard setPropertyList:@[filename] forType:type];
    return pasteboard;
}

+ (NSPasteboard *)pasteboardByFilteringData:(NSData *)data ofType:(NSPasteboardType)type {
    NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
    [pasteboard declareTypes:@[type] owner:nil];
    [pasteboard setData:data forType:type];
    return pasteboard;
}

+ (NSPasteboard *)pasteboardByFilteringTypesInPasteboard:(NSPasteboard *)pboard {
    NSPasteboard *pasteboard = [NSPasteboard pasteboardWithUniqueName];
    NSArray<NSPasteboardType> *types = pboard.types ?: @[];
    [pasteboard declareTypes:types owner:nil];
    for (NSPasteboardType type in types) {
        NSData *data = [pboard dataForType:type];
        if (data != nil) [pasteboard setData:data forType:type];
    }
    return pasteboard;
}

- (BOOL)writeFileContents:(NSString *)filename {
    NSFileWrapper *wrapper = [[NSFileWrapper alloc] initWithURL:[NSURL fileURLWithPath:filename] options:NSFileWrapperReadingImmediate error:NULL];
    return wrapper != nil && [self writeFileWrapper:wrapper];
}

// QUIRK: the wrapper goes on as its serialized form under the plain file
// contents type and the one typed by the file name's extension, the typed
// one first, without the types being declared first (macOS 27.0.1).
// Pinned by PasteboardServicesTests.
- (BOOL)writeFileWrapper:(NSFileWrapper *)wrapper {
    NSData *data = wrapper.serializedRepresentation;
    if (data == nil) return NO;
    NSString *extension = (wrapper.preferredFilename ?: wrapper.filename).pathExtension;
    NSMutableArray<NSPasteboardType> *types = [NSMutableArray array];
    NSPasteboardType typed = NSCreateFileContentsPboardType(extension);
    if (typed != nil) [types addObject:typed];
    [types addObject:NSFileContentsPboardType];
    [self addTypes:types owner:nil];
    BOOL written = YES;
    for (NSPasteboardType type in types) written = [self setData:data forType:type] && written;
    return written;
}

- (nullable NSFileWrapper *)readFileWrapper {
    NSData *data = [self dataForType:NSFileContentsPboardType];
    if (data == nil) {
        for (NSPasteboardType type in self.types) {
            if ([type hasPrefix:TypedFileContentsPrefix]) {
                data = [self dataForType:type];
                break;
            }
        }
    }
    return data != nil ? [[NSFileWrapper alloc] initWithSerializedRepresentation:data] : nil;
}

- (nullable NSString *)readFileContentsType:(nullable NSPasteboardType)type toFile:(NSString *)filename {
    NSData *data = type != nil ? [self dataForType:NSCreateFileContentsPboardType(type) ?: type] : nil;
    NSFileWrapper *wrapper = data != nil ? [[NSFileWrapper alloc] initWithSerializedRepresentation:data] : [self readFileWrapper];
    if (wrapper == nil) return nil;
    NSString *path = filename;
    NSString *extension = type.length > 0 ? type : (wrapper.preferredFilename ?: wrapper.filename).pathExtension;
    if (path.pathExtension.length == 0 && extension.length > 0) path = [path stringByAppendingPathExtension:extension];
    NSError *error = nil;
    if (![wrapper writeToURL:[NSURL fileURLWithPath:path] options:NSFileWrapperWritingAtomic originalContentsURL:nil error:&error]) return nil;
    return path;
}

@end

@implementation NSPasteboardItem (NSPasteboardItemServices)

/// The item's text, or nil with the handler told when the item is on no pasteboard.
- (BOOL)_appKitCanDetect:(void (^)(NSError *))fail {
    if (self._appKitIsOnPasteboard) return YES;
    // QUIRK: an item not yet written to a pasteboard answers error 67587
    // with no result (macOS 27.0.1). Pinned by PasteboardServicesTests.
    fail(DetectionError(@"Detection unavailable because NSPasteboardItem is not yet associated with a pasteboard instance."));
    return NO;
}

- (void)detectPatternsForPatterns:(NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(void (^)(NSSet<NSPasteboardDetectionPattern> *_Nullable, NSError *_Nullable))completionHandler {
    if (![self _appKitCanDetect:^(NSError *error) { completionHandler(nil, error); }]) return;
    DetectPatterns([self stringForType:NSPasteboardTypeString], patterns, completionHandler);
}

- (void)detectValuesForPatterns:(NSSet<NSPasteboardDetectionPattern> *)patterns completionHandler:(void (^)(NSDictionary<NSPasteboardDetectionPattern, id> *_Nullable, NSError *_Nullable))completionHandler {
    if (![self _appKitCanDetect:^(NSError *error) { completionHandler(nil, error); }]) return;
    DetectPatternValues([self stringForType:NSPasteboardTypeString], patterns, completionHandler);
}

- (void)detectMetadataForTypes:(NSSet<NSPasteboardMetadataType> *)types completionHandler:(void (^)(NSDictionary<NSPasteboardMetadataType, id> *_Nullable, NSError *_Nullable))completionHandler {
    if (![self _appKitCanDetect:^(NSError *error) { completionHandler(nil, error); }]) return;
    DetectMetadata([self stringForType:NSPasteboardTypeString], completionHandler);
}

@end

// MARK: URLs and colors

@implementation NSURL (NSPasteboardSupport)

+ (nullable NSURL *)URLFromPasteboard:(NSPasteboard *)pasteBoard {
    NSString *string = [pasteBoard stringForType:NSPasteboardTypeURL];
    if (string.length > 0) return [NSURL URLWithString:string];
    NSArray *older = [pasteBoard propertyListForType:NSURLPboardType];
    if ([older isKindOfClass:[NSArray class]] && [older.firstObject isKindOfClass:[NSString class]]) return [NSURL URLWithString:older.firstObject];
    NSArray *names = [pasteBoard propertyListForType:NSFilenamesPboardType];
    if ([names isKindOfClass:[NSArray class]] && [names.firstObject isKindOfClass:[NSString class]]) return [NSURL fileURLWithPath:names.firstObject];
    NSString *file = [pasteBoard stringForType:NSPasteboardTypeFileURL];
    return file.length > 0 ? [NSURL URLWithString:file] : nil;
}

// QUIRK: the URL is written only to a pasteboard that declared a URL type,
// as its string and as the older list of the string and an empty string
// (macOS 27.0.1, writing to cleared and to declared pasteboards). Pinned by
// PasteboardServicesTests.
- (void)writeToPasteboard:(NSPasteboard *)pasteBoard {
    NSArray<NSPasteboardType> *types = pasteBoard.types ?: @[];
    if (![types containsObject:NSPasteboardTypeURL] && ![types containsObject:NSURLPboardType]) return;
    NSString *string = self.absoluteString;
    [pasteBoard addTypes:@[NSPasteboardTypeURL, NSURLPboardType] owner:nil];
    [pasteBoard setString:string forType:NSPasteboardTypeURL];
    [pasteBoard setPropertyList:@[string, @""] forType:NSURLPboardType];
}

@end

@implementation NSColor (NSColorServices)

+ (NSColor *)scrubberTexturedBackgroundColor {
    static NSColor *color;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSImage *strip = [NSImage imageWithSize:NSMakeSize(4, 1) flipped:NO drawingHandler:^BOOL(NSRect rect) {
            static const CGFloat grays[4] = { 0.28, 0.25, 0.25, 0.22 };
            for (NSInteger column = 0; column < 4; column++) {
                [[NSColor colorWithCalibratedWhite:grays[column] alpha:1] setFill];
                NSRectFill(NSMakeRect(column, 0, 1, 1));
            }
            return YES;
        }];
        color = [NSColor colorWithPatternImage:strip];
    });
    return color;
}

+ (nullable NSColor *)colorFromPasteboard:(NSPasteboard *)pasteBoard {
    NSData *data = [pasteBoard dataForType:NSPasteboardTypeColor] ?: [pasteBoard dataForType:NSColorPboardType];
    if (data == nil) return nil;
    NSColor *color = [NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:data error:NULL];
    return [color isKindOfClass:[NSColor class]] ? color : nil;
}

// QUIRK: the color is written only to a pasteboard that declared a color
// type (macOS 27.0.1, writing to cleared and to declared pasteboards).
// Pinned by PasteboardServicesTests.
- (void)writeToPasteboard:(NSPasteboard *)pasteBoard {
    NSArray<NSPasteboardType> *types = pasteBoard.types ?: @[];
    if (![types containsObject:NSPasteboardTypeColor] && ![types containsObject:NSColorPboardType]) return;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:NULL];
    if (data == nil) return;
    [pasteBoard addTypes:@[NSPasteboardTypeColor, NSColorPboardType] owner:nil];
    [pasteBoard setData:data forType:NSPasteboardTypeColor];
    [pasteBoard setData:data forType:NSColorPboardType];
}

+ (NSArray<NSPasteboardType> *)readableTypesForPasteboard:(NSPasteboard *)pasteboard {
    return @[NSPasteboardTypeColor];
}

- (NSArray<NSPasteboardType> *)writableTypesForPasteboard:(NSPasteboard *)pasteboard {
    return @[NSPasteboardTypeColor];
}

- (nullable id)pasteboardPropertyListForType:(NSPasteboardType)type {
    if (![type isEqualToString:NSPasteboardTypeColor]) return nil;
    return [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:NULL];
}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
