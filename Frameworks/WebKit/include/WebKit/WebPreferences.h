#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WebCacheModel : NSUInteger;
typedef enum WebCacheModel WebCacheModel;

enum API_DEPRECATED("No longer supported.", macos(10.5, 10.14)) WebCacheModel : NSUInteger {
    WebCacheModelDocumentViewer = 0,
    WebCacheModelDocumentBrowser = 1,
    WebCacheModelPrimaryWebBrowser = 2
};
struct WebPreferencesPrivate;
typedef struct WebPreferencesPrivate WebPreferencesPrivate;
extern NSString *WebPreferencesChangedNotification API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@interface WebPreferences : NSObject <NSCoding> {
@private
    WebPreferencesPrivate *_private;
}
+ (WebPreferences *)standardPreferences;
- (instancetype)initWithIdentifier:(NSString *)anIdentifier;
@property (readonly, copy, nonatomic) NSString *identifier;
@property (copy, nonatomic) NSString *standardFontFamily;
@property (copy, nonatomic) NSString *fixedFontFamily;
@property (copy, nonatomic) NSString *serifFontFamily;
@property (copy, nonatomic) NSString *sansSerifFontFamily;
@property (copy, nonatomic) NSString *cursiveFontFamily;
@property (copy, nonatomic) NSString *fantasyFontFamily;
@property (nonatomic) int defaultFontSize;
@property (nonatomic) int defaultFixedFontSize;
@property (nonatomic) int minimumFontSize;
@property (nonatomic) int minimumLogicalFontSize;
@property (copy, nonatomic) NSString *defaultTextEncodingName;
@property (nonatomic) BOOL userStyleSheetEnabled;
@property (nonatomic, strong) NSURL *userStyleSheetLocation;
@property (getter=isJavaEnabled, nonatomic) BOOL javaEnabled API_DEPRECATED("No longer supported.", macos(10.3, 10.15));
@property (getter=isJavaScriptEnabled, nonatomic) BOOL javaScriptEnabled;
@property (nonatomic) BOOL javaScriptCanOpenWindowsAutomatically;
@property (getter=arePlugInsEnabled, nonatomic) BOOL plugInsEnabled;
@property (nonatomic) BOOL allowsAnimatedImages;
@property (nonatomic) BOOL allowsAnimatedImageLooping;
@property (nonatomic) BOOL loadsImagesAutomatically;
@property (nonatomic) BOOL autosaves;
@property (nonatomic) BOOL shouldPrintBackgrounds;
@property (nonatomic) BOOL privateBrowsingEnabled;
@property (nonatomic) BOOL tabsToLinks;
@property (nonatomic) BOOL usesPageCache;
@property (nonatomic) WebCacheModel cacheModel;
@property (nonatomic) BOOL suppressesIncrementalRendering;
@property (nonatomic) BOOL allowsAirPlayForMediaPlayback;
@end

#ifdef __cplusplus
}
#endif
