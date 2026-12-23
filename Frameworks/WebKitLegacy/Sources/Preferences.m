#import "Internal.h"

/// Values are the object's own, or else the user's defaults, or else those of Defaults(). An engine would go by them.
@implementation WebPreferences {
    NSMutableDictionary<NSString *, id> *_values;
    BOOL _respectsStyleKeys, _allowsDOMPaste;
}
@synthesize identifier = _identifier, autosaves = _autosaves;

// The names in the user's defaults, after the identifier. They and the values are as on macOS 27.0; `testPreferences` pins them.
static NSString *const StandardFont = @"WebKitStandardFont", *const FixedFont = @"WebKitFixedFont", *const SerifFont = @"WebKitSerifFont", *const SansSerifFont = @"WebKitSansSerifFont",
                *const CursiveFont = @"WebKitCursiveFont", *const FantasyFont = @"WebKitFantasyFont", *const FontSize = @"WebKitDefaultFontSize", *const FixedFontSize = @"WebKitDefaultFixedFontSize",
                *const MinimumFontSize = @"WebKitMinimumFontSize", *const MinimumLogicalFontSize = @"WebKitMinimumLogicalFontSize", *const EncodingName = @"WebKitDefaultTextEncodingName",
                *const UsesStyleSheet = @"WebKitUserStyleSheetEnabledPreferenceKey", *const StyleSheet = @"WebKitUserStyleSheetLocationPreferenceKey", *const JavaScript = @"WebKitJavaScriptEnabled",
                *const OpensWindows = @"WebKitJavaScriptCanOpenWindowsAutomatically", *const AnimatedImages = @"WebKitAllowAnimatedImagesPreferenceKey",
                *const ImageLooping = @"WebKitAllowAnimatedImageLoopingPreferenceKey", *const LoadsImages = @"WebKitDisplayImagesKey", *const PrintsBackgrounds = @"WebKitShouldPrintBackgroundsPreferenceKey",
                *const PrivateBrowsing = @"WebKitPrivateBrowsingEnabled", *const TabsToLinks = @"WebKitTabToLinksPreferenceKey", *const PageCache = @"WebKitUsesPageCachePreferenceKey",
                *const CacheModel = @"WebKitCacheModelPreferenceKey", *const SuppressesRendering = @"WebKitSuppressesIncrementalRendering", *const AirPlay = @"WebKitMediaPlaybackAllowsAirPlay";

/// The encoding of pages that name none, if a program asked for the system's.
static NSString *initialEncoding;

static NSDictionary<NSString *, id> *Defaults(void) {
    static NSDictionary *defaults;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        defaults = @{StandardFont: @"Times", FixedFont: @"Courier", SerifFont: @"Times", SansSerifFont: @"Helvetica", CursiveFont: @"Apple Chancery", FantasyFont: @"Papyrus", FontSize: @16,
                     FixedFontSize: @13, MinimumLogicalFontSize: @9, EncodingName: @"ISO-8859-1", JavaScript: @YES, OpensWindows: @YES, AnimatedImages: @YES, ImageLooping: @YES, LoadsImages: @YES,
                     PageCache: @YES, AirPlay: @YES};
    });
    return defaults;
}

/// Those that somebody has, by identifier.
static NSMapTable<NSString *, WebPreferences *> *Known(void) {
    static NSMapTable *known;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ known = [NSMapTable strongToWeakObjectsMapTable]; });
    return known;
}

- (instancetype)initWithNewIdentifier:(NSString *)identifier {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _values = [NSMutableDictionary new];
        if (identifier) [Known() setObject:self forKey:_identifier];
    }
    return self;
}
+ (WebPreferences *)standardPreferences {
    static WebPreferences *standard;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        standard = [[WebPreferences alloc] initWithNewIdentifier:nil];
        standard->_autosaves = YES;
    });
    return standard;
}
+ (WebPreferences *)preferencesWithIdentifier:(NSString *)identifier {
    if (!identifier) return self.standardPreferences;
    return [Known() objectForKey:identifier] ?: [[self alloc] initWithNewIdentifier:identifier];
}
/// QUIRK: there is one object for an identifier, and the standard one for none. Observed on macOS 27.0; `testPreferences` pins it.
- (instancetype)initWithIdentifier:(NSString *)identifier { return [WebPreferences preferencesWithIdentifier:identifier]; }
/// It gets an identifier that no other has.
- (instancetype)init {
    static NSUInteger count;
    return [self initWithNewIdentifier:[NSString stringWithFormat:@"WebPreferences%lu", (unsigned long)++count]];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.identifier forKey:@"Identifier"];
    [coder encodeObject:_values forKey:@"Values"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSString *identifier = [coder decodeObjectForKey:@"Identifier"];
    WebPreferences *known = identifier ? [Known() objectForKey:identifier] : nil;
    if (known) return known;
    if ((self = identifier ? [self initWithNewIdentifier:identifier] : [self init])) {
        NSDictionary *values = [coder decodeObjectForKey:@"Values"];
        if ([values isKindOfClass:NSDictionary.class]) [_values addEntriesFromDictionary:values];
    }
    return self;
}

- (id)get:(NSString *)name {
    return _values[name] ?: [NSUserDefaults.standardUserDefaults objectForKey:[self.identifier ?: @"" stringByAppendingString:name]] ?: (name == EncodingName ? initialEncoding : nil) ?: Defaults()[name];
}
- (void)set:(id)value name:(NSString *)name {
    id old = [self get:name];
    if (old == value || [old isEqual:value]) return;
    _values[name] = value;
    if (self.autosaves) [NSUserDefaults.standardUserDefaults setObject:value forKey:[self.identifier ?: @"" stringByAppendingString:name]];
    [NSNotificationCenter.defaultCenter postNotificationName:WebPreferencesChangedNotification object:self];
}

#define TEXT(getter, setter, key) \
    - (NSString *)getter { return [[self get:key] description]; } \
    - (void)setter:(NSString *)value { [self set:[value copy] name:key]; }
#define NUMBER(type, method, getter, setter, key) \
    - (type)getter { return (type)[[self get:key] method]; } \
    - (void)setter:(type)value { [self set:@(value) name:key]; }

TEXT(standardFontFamily, setStandardFontFamily, StandardFont)
TEXT(fixedFontFamily, setFixedFontFamily, FixedFont)
TEXT(serifFontFamily, setSerifFontFamily, SerifFont)
TEXT(sansSerifFontFamily, setSansSerifFontFamily, SansSerifFont)
TEXT(cursiveFontFamily, setCursiveFontFamily, CursiveFont)
TEXT(fantasyFontFamily, setFantasyFontFamily, FantasyFont)
TEXT(defaultTextEncodingName, setDefaultTextEncodingName, EncodingName)
NUMBER(int, intValue, defaultFontSize, setDefaultFontSize, FontSize)
NUMBER(int, intValue, defaultFixedFontSize, setDefaultFixedFontSize, FixedFontSize)
NUMBER(int, intValue, minimumFontSize, setMinimumFontSize, MinimumFontSize)
NUMBER(int, intValue, minimumLogicalFontSize, setMinimumLogicalFontSize, MinimumLogicalFontSize)
NUMBER(WebCacheModel, integerValue, cacheModel, setCacheModel, CacheModel)
NUMBER(BOOL, boolValue, userStyleSheetEnabled, setUserStyleSheetEnabled, UsesStyleSheet)
NUMBER(BOOL, boolValue, isJavaScriptEnabled, setJavaScriptEnabled, JavaScript)
NUMBER(BOOL, boolValue, javaScriptCanOpenWindowsAutomatically, setJavaScriptCanOpenWindowsAutomatically, OpensWindows)
NUMBER(BOOL, boolValue, allowsAnimatedImages, setAllowsAnimatedImages, AnimatedImages)
NUMBER(BOOL, boolValue, allowsAnimatedImageLooping, setAllowsAnimatedImageLooping, ImageLooping)
NUMBER(BOOL, boolValue, loadsImagesAutomatically, setLoadsImagesAutomatically, LoadsImages)
NUMBER(BOOL, boolValue, shouldPrintBackgrounds, setShouldPrintBackgrounds, PrintsBackgrounds)
NUMBER(BOOL, boolValue, privateBrowsingEnabled, setPrivateBrowsingEnabled, PrivateBrowsing)
NUMBER(BOOL, boolValue, tabsToLinks, setTabsToLinks, TabsToLinks)
NUMBER(BOOL, boolValue, usesPageCache, setUsesPageCache, PageCache)
NUMBER(BOOL, boolValue, suppressesIncrementalRendering, setSuppressesIncrementalRendering, SuppressesRendering)
NUMBER(BOOL, boolValue, allowsAirPlayForMediaPlayback, setAllowsAirPlayForMediaPlayback, AirPlay)

// No header declares these.
// QUIRK: the system's encoding is ISO-8859-1 too, but in small letters. The two settings are NO until they are set. Observed on macOS 27.0.1; `testHidden` pins it.
+ (void)_setInitialDefaultTextEncodingToSystemEncoding { initialEncoding = @"iso-8859-1"; }
- (BOOL)respectStandardStyleKeyEquivalents { return _respectsStyleKeys; }
- (void)setRespectStandardStyleKeyEquivalents:(BOOL)respects { _respectsStyleKeys = respects; }
- (BOOL)isDOMPasteAllowed { return _allowsDOMPaste; }
- (void)setDOMPasteAllowed:(BOOL)isAllowed { _allowsDOMPaste = isAllowed; }

/// The defaults have the path of a file, or else the address.
- (NSURL *)userStyleSheetLocation {
    NSString *place = [self get:StyleSheet];
    return !place.length ? nil : place.isAbsolutePath ? [NSURL fileURLWithPath:place] : [NSURL URLWithString:place];
}
- (void)setUserStyleSheetLocation:(NSURL *)url { [self set:url.fileURL ? url.path : url.absoluteString ?: @"" name:StyleSheet]; }

// QUIRK: these stay NO. Observed for Java on macOS 27.0; `testPreferences` pins it. Plug-ins aren't there either.
- (BOOL)isJavaEnabled { return NO; }
- (void)setJavaEnabled:(BOOL)isEnabled {}
- (BOOL)arePlugInsEnabled { return NO; }
- (void)setPlugInsEnabled:(BOOL)areEnabled {}

@end
