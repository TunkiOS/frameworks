#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKDataDetectorTypes.h>
#import <WebKit/WKFoundation.h>
#import <AppKit/AppKit.h>

@class WKPreferences;
@class WKProcessPool;
@class WKUserContentController;
@class WKWebExtensionController;
@class WKWebpagePreferences;
@class WKWebsiteDataStore;
@protocol WKURLSchemeHandler;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKUserInterfaceDirectionPolicy : NSInteger;
typedef enum WKUserInterfaceDirectionPolicy WKUserInterfaceDirectionPolicy;

enum API_AVAILABLE(macos(10.12)) WKUserInterfaceDirectionPolicy : NSInteger {
    WKUserInterfaceDirectionPolicyContent,
    WKUserInterfaceDirectionPolicySystem
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) WKAudiovisualMediaTypes : NSUInteger;
typedef enum WKAudiovisualMediaTypes WKAudiovisualMediaTypes;

enum API_AVAILABLE(macos(10.12), ios(10.0)) WKAudiovisualMediaTypes : NSUInteger {
    WKAudiovisualMediaTypeNone = 0,
    WKAudiovisualMediaTypeAudio = 1 << 0,
    WKAudiovisualMediaTypeVideo = 1 << 1,
    WKAudiovisualMediaTypeAll = (9223372036854775807L * 2UL + 1UL)
};

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKWebViewConfiguration : NSObject <NSSecureCoding, NSCopying>
@property (nonatomic, strong) WKProcessPool * _Nonnull processPool API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), visionos(1.0, 1.0));
@property (nonatomic, strong) WKPreferences * _Nonnull preferences;
@property (nonatomic, strong) WKUserContentController * _Nonnull userContentController;
@property (nonatomic, strong, nullable) WKWebExtensionController *webExtensionController API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4));
@property (nonatomic, strong) WKWebsiteDataStore * _Nonnull websiteDataStore API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL suppressesIncrementalRendering;
@property (copy, nonatomic, nullable) NSString *applicationNameForUserAgent API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL allowsAirPlayForMediaPlayback API_AVAILABLE(ios(9.0), macos(10.11));
@property (nonatomic) BOOL showsSystemScreenTimeBlockingView API_AVAILABLE(ios(26.0), macos(26.0));
@property (nonatomic) BOOL upgradeKnownHostsToHTTPS API_AVAILABLE(ios(14.5), macos(11.3));
@property (nonatomic) WKAudiovisualMediaTypes mediaTypesRequiringUserActionForPlayback API_AVAILABLE(ios(10.0), macos(10.12));
@property (copy, nonatomic, null_resettable) WKWebpagePreferences *defaultWebpagePreferences API_AVAILABLE(ios(13.0), macos(10.15));
@property (nonatomic) BOOL limitsNavigationsToAppBoundDomains API_AVAILABLE(ios(14.0), macos(11.0));
@property (nonatomic) BOOL allowsInlinePredictions API_AVAILABLE(ios(17.0), macos(14.0));
@property (nonatomic) WKUserInterfaceDirectionPolicy userInterfaceDirectionPolicy API_AVAILABLE(macos(10.12));
- (void)setURLSchemeHandler:(nullable id<WKURLSchemeHandler>)urlSchemeHandler forURLScheme:(nonnull NSString *)urlScheme API_AVAILABLE(macos(10.13), ios(11.0));
- (nullable id<WKURLSchemeHandler>)urlSchemeHandlerForURLScheme:(nonnull NSString *)urlScheme API_AVAILABLE(macos(10.13), ios(11.0));
@property (nonatomic) BOOL supportsAdaptiveImageGlyph API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0));
@property (nonatomic) NSWritingToolsBehavior writingToolsBehavior API_AVAILABLE(macos(15.0));
@end

#ifdef __cplusplus
}
#endif
