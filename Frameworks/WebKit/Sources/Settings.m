#import "Internal.h"

// How pages behave and look. An engine would go by these.

NSError *WKMakeError(WKErrorCode code, NSString *description) {
    return [NSError errorWithDomain:WKErrorDomain code:code userInfo:description ? @{NSLocalizedDescriptionKey: description} : nil];
}
void WKLater(dispatch_block_t work) { dispatch_async(dispatch_get_main_queue(), work); }
NSURL *WKDataFolder(void) {
    NSURL *library = [NSFileManager.defaultManager URLsForDirectory:NSLibraryDirectory inDomains:NSUserDomainMask].firstObject;
    return [[library URLByAppendingPathComponent:@"WebKit"] URLByAppendingPathComponent:NSBundle.mainBundle.bundleIdentifier ?: NSProcessInfo.processInfo.processName];
}

/// Decodes a truth value, unless there is none.
#define DECODE_BOOL(name) \
    if ([coder containsValueForKey:@ #name]) self.name = [coder decodeBoolForKey:@ #name]

@implementation WKPreferences {
    BOOL _developerExtrasEnabled, _allowFileAccessFromFileURLs, _javaScriptEnabled, _javaEnabled, _plugInsEnabled;
}

- (instancetype)init {
    if ((self = [super init])) {
        _javaScriptEnabled = _javaScriptCanOpenWindowsAutomatically = _fraudulentWebsiteWarningEnabled = _textInteractionEnabled = _siteSpecificQuirksModeEnabled = YES;
    }
    return self;
}

// QUIRK: programs set these two by their names, with -setValue:forKey:. Observed on macOS 27.0, where both are NO at first; `testSettings` pins it.
- (BOOL)_developerExtrasEnabled { return _developerExtrasEnabled; }
- (void)_setDeveloperExtrasEnabled:(BOOL)isEnabled { _developerExtrasEnabled = isEnabled; }
- (BOOL)_allowFileAccessFromFileURLs { return _allowFileAccessFromFileURLs; }
- (void)_setAllowFileAccessFromFileURLs:(BOOL)isAllowed { _allowFileAccessFromFileURLs = isAllowed; }

+ (BOOL)supportsSecureCoding { return YES; }
// QUIRK: only these are archived. Observed on macOS 27.0; `testSettings` pins it.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeDouble:self.minimumFontSize forKey:@"minimumFontSize"];
    [coder encodeBool:self.javaScriptCanOpenWindowsAutomatically forKey:@"javaScriptCanOpenWindowsAutomatically"];
    [coder encodeBool:self.javaScriptEnabled forKey:@"javaScriptEnabled"];
    [coder encodeBool:self.shouldPrintBackgrounds forKey:@"shouldPrintBackgrounds"];
    [coder encodeBool:self.tabFocusesLinks forKey:@"tabFocusesLinks"];
    [coder encodeBool:self.textInteractionEnabled forKey:@"textInteractionEnabled"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        self.minimumFontSize = [coder decodeDoubleForKey:@"minimumFontSize"];
        DECODE_BOOL(javaScriptCanOpenWindowsAutomatically);
        DECODE_BOOL(javaScriptEnabled);
        DECODE_BOOL(shouldPrintBackgrounds);
        DECODE_BOOL(tabFocusesLinks);
        DECODE_BOOL(textInteractionEnabled);
    }
    return self;
}

@end

@implementation WKPreferences (WKDeprecated)
- (BOOL)javaScriptEnabled { return _javaScriptEnabled; }
- (void)setJavaScriptEnabled:(BOOL)isEnabled { _javaScriptEnabled = isEnabled; }
- (BOOL)javaEnabled { return _javaEnabled; }
- (void)setJavaEnabled:(BOOL)isEnabled { _javaEnabled = isEnabled; }
- (BOOL)plugInsEnabled { return _plugInsEnabled; }
- (void)setPlugInsEnabled:(BOOL)isEnabled { _plugInsEnabled = isEnabled; }
@end

@interface WKWebpagePreferences (Copying) <NSCopying>
@end

@implementation WKWebpagePreferences

- (instancetype)init {
    if ((self = [super init])) _allowsContentJavaScript = YES;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    WKWebpagePreferences *copy = [[self.class allocWithZone:zone] init];
    copy.preferredContentMode = self.preferredContentMode;
    copy.allowsContentJavaScript = self.allowsContentJavaScript;
    copy.lockdownModeEnabled = self.lockdownModeEnabled;
    copy.preferredHTTPSNavigationPolicy = self.preferredHTTPSNavigationPolicy;
    copy.securityRestrictionMode = self.securityRestrictionMode;
    copy.alternateRequest = self.alternateRequest;
    copy.overrideReferrer = self.overrideReferrer;
    copy.allowsJSHandleCreationInPageWorld = self.allowsJSHandleCreationInPageWorld;
    copy.globalPrivacyControlEnabled = self.globalPrivacyControlEnabled;
    return copy;
}

@end

@implementation WKSnapshotConfiguration

- (instancetype)init {
    if ((self = [super init])) {
        _rect = CGRectNull;
        _afterScreenUpdates = YES;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    WKSnapshotConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy.rect = self.rect;
    copy.snapshotWidth = self.snapshotWidth;
    copy.afterScreenUpdates = self.afterScreenUpdates;
    return copy;
}

@end

@implementation WKPDFConfiguration

- (instancetype)init {
    if ((self = [super init])) _rect = CGRectNull;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    WKPDFConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy.rect = self.rect;
    copy.allowTransparentBackground = self.allowTransparentBackground;
    return copy;
}

@end

@implementation WKFindConfiguration

- (instancetype)init {
    if ((self = [super init])) _wraps = YES;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    WKFindConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy.backwards = self.backwards;
    copy.caseSensitive = self.caseSensitive;
    copy.wraps = self.wraps;
    return copy;
}

@end

@implementation WKFindResult
- (id)copyWithZone:(NSZone *)zone { return self; }
@end

@implementation WKWindowFeatures
@end

@implementation WKOpenPanelParameters
@end

@implementation WKProcessPool
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (instancetype)initWithCoder:(NSCoder *)coder { return [self init]; }
@end

@implementation WKWebViewConfiguration {
    /// By scheme, in small letters.
    NSMutableDictionary<NSString *, id<WKURLSchemeHandler>> *_schemeHandlers;
    BOOL _allowUniversalAccessFromFileURLs, _drawsBackground;
}
// Each is made when it is first asked for.
@synthesize processPool = _processPool, preferences = _preferences, userContentController = _userContentController, websiteDataStore = _websiteDataStore,
            defaultWebpagePreferences = _defaultWebpagePreferences;

- (instancetype)init {
    if ((self = [super init])) {
        _schemeHandlers = [NSMutableDictionary new];
        _allowsAirPlayForMediaPlayback = _upgradeKnownHostsToHTTPS = _showsSystemScreenTimeBlockingView = _drawsBackground = YES;
    }
    return self;
}

- (WKProcessPool *)processPool { return _processPool ?: (_processPool = [WKProcessPool new]); }
- (WKPreferences *)preferences { return _preferences ?: (_preferences = [WKPreferences new]); }
- (WKUserContentController *)userContentController { return _userContentController ?: (_userContentController = [WKUserContentController new]); }
- (WKWebsiteDataStore *)websiteDataStore { return _websiteDataStore ?: (_websiteDataStore = WKWebsiteDataStore.defaultDataStore); }
- (WKWebpagePreferences *)defaultWebpagePreferences { return _defaultWebpagePreferences ?: (_defaultWebpagePreferences = [WKWebpagePreferences new]); }

- (void)setURLSchemeHandler:(id<WKURLSchemeHandler>)handler forURLScheme:(NSString *)scheme {
    NSString *name = scheme.lowercaseString;
    if (!WKIsValidScheme(scheme)) [NSException raise:NSInvalidArgumentException format:@"'%@' is not a valid URL scheme", scheme];
    if (WKIsNativeScheme(scheme)) [NSException raise:NSInvalidArgumentException format:@"'%@' is a URL scheme that WKWebView handles natively", scheme];
    if (_schemeHandlers[name]) [NSException raise:NSInvalidArgumentException format:@"URL scheme '%@' already has a registered URL scheme handler", scheme];
    _schemeHandlers[name] = handler;
}
- (id<WKURLSchemeHandler>)urlSchemeHandlerForURLScheme:(NSString *)scheme { return _schemeHandlers[scheme.lowercaseString]; }

// QUIRK: programs set these two by their names, with -setValue:forKey:. Observed on macOS 27.0; `testSettings` pins it.
- (BOOL)_allowUniversalAccessFromFileURLs { return _allowUniversalAccessFromFileURLs; }
- (void)_setAllowUniversalAccessFromFileURLs:(BOOL)isAllowed { _allowUniversalAccessFromFileURLs = isAllowed; }
- (BOOL)_drawsBackground { return _drawsBackground; }
- (void)_setDrawsBackground:(BOOL)draws { _drawsBackground = draws; }

/// The copy has the same objects, not copies of them.
///
/// QUIRK: those that nobody asked for aren't there yet, and the copy makes its own. Observed on macOS 27.0; `testSettings` pins it.
- (id)copyWithZone:(NSZone *)zone {
    WKWebViewConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy->_processPool = _processPool;
    copy->_preferences = _preferences;
    copy->_userContentController = _userContentController;
    copy->_websiteDataStore = self.websiteDataStore;
    copy->_defaultWebpagePreferences = _defaultWebpagePreferences;
    copy->_schemeHandlers = [_schemeHandlers mutableCopy];
    copy->_allowUniversalAccessFromFileURLs = _allowUniversalAccessFromFileURLs;
    copy->_drawsBackground = _drawsBackground;
    copy.webExtensionController = self.webExtensionController;
    copy.suppressesIncrementalRendering = self.suppressesIncrementalRendering;
    copy.applicationNameForUserAgent = self.applicationNameForUserAgent;
    copy.allowsAirPlayForMediaPlayback = self.allowsAirPlayForMediaPlayback;
    copy.showsSystemScreenTimeBlockingView = self.showsSystemScreenTimeBlockingView;
    copy.upgradeKnownHostsToHTTPS = self.upgradeKnownHostsToHTTPS;
    copy.mediaTypesRequiringUserActionForPlayback = self.mediaTypesRequiringUserActionForPlayback;
    copy.limitsNavigationsToAppBoundDomains = self.limitsNavigationsToAppBoundDomains;
    copy.allowsInlinePredictions = self.allowsInlinePredictions;
    copy.userInterfaceDirectionPolicy = self.userInterfaceDirectionPolicy;
    copy.supportsAdaptiveImageGlyph = self.supportsAdaptiveImageGlyph;
    copy.writingToolsBehavior = self.writingToolsBehavior;
    return copy;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.processPool forKey:@"processPool"];
    [coder encodeObject:self.preferences forKey:@"preferences"];
    [coder encodeObject:self.userContentController forKey:@"userContentController"];
    [coder encodeObject:self.websiteDataStore forKey:@"websiteDataStore"];
    [coder encodeBool:_drawsBackground forKey:@"drawsBackground"];
    [coder encodeBool:self.suppressesIncrementalRendering forKey:@"suppressesIncrementalRendering"];
    [coder encodeBool:self.allowsAirPlayForMediaPlayback forKey:@"allowsAirPlayForMediaPlayback"];
    [coder encodeInteger:self.userInterfaceDirectionPolicy forKey:@"userInterfaceDirectionPolicy"];
    if (self.applicationNameForUserAgent) [coder encodeObject:self.applicationNameForUserAgent forKey:@"applicationNameForUserAgent"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        _processPool = [coder decodeObjectOfClass:WKProcessPool.class forKey:@"processPool"];
        _preferences = [coder decodeObjectOfClass:WKPreferences.class forKey:@"preferences"];
        _userContentController = [coder decodeObjectOfClass:WKUserContentController.class forKey:@"userContentController"];
        _websiteDataStore = [coder decodeObjectOfClass:WKWebsiteDataStore.class forKey:@"websiteDataStore"];
        if ([coder containsValueForKey:@"drawsBackground"]) _drawsBackground = [coder decodeBoolForKey:@"drawsBackground"];
        DECODE_BOOL(suppressesIncrementalRendering);
        DECODE_BOOL(allowsAirPlayForMediaPlayback);
        self.userInterfaceDirectionPolicy = [coder decodeIntegerForKey:@"userInterfaceDirectionPolicy"];
        self.applicationNameForUserAgent = [coder decodeObjectOfClass:NSString.class forKey:@"applicationNameForUserAgent"];
    }
    return self;
}

@end
