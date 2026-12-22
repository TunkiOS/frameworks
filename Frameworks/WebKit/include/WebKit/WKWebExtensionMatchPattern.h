#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKWebExtension;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((visibility("default"))) extern const NSErrorDomain WKWebExtensionMatchPatternErrorDomain __attribute__((swift_name("WKWebExtensionMatchPattern.errorDomain")));
enum WKWebExtensionMatchPatternError : NSInteger;
typedef enum WKWebExtensionMatchPatternError WKWebExtensionMatchPatternError;

enum __attribute__((ns_error_domain(WKWebExtensionMatchPatternErrorDomain))) __attribute__((swift_name("WKWebExtensionMatchPattern.Error"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionMatchPatternError : NSInteger {
    WKWebExtensionMatchPatternErrorUnknown = 1,
    WKWebExtensionMatchPatternErrorInvalidScheme,
    WKWebExtensionMatchPatternErrorInvalidHost,
    WKWebExtensionMatchPatternErrorInvalidPath
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) WKWebExtensionMatchPatternOptions : NSUInteger;
typedef enum WKWebExtensionMatchPatternOptions WKWebExtensionMatchPatternOptions;

enum __attribute__((swift_name("WKWebExtensionMatchPattern.Options"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) WKWebExtensionMatchPatternOptions : NSUInteger {
    WKWebExtensionMatchPatternOptionsNone = 0,
    WKWebExtensionMatchPatternOptionsIgnoreSchemes = 1 << 0,
    WKWebExtensionMatchPatternOptionsIgnorePaths = 1 << 1,
    WKWebExtensionMatchPatternOptionsMatchBidirectionally = 1 << 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.MatchPattern")))
@interface WKWebExtensionMatchPattern : NSObject <NSSecureCoding, NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)registerCustomURLScheme:(nonnull NSString *)urlScheme;
+ (nonnull instancetype)allURLsMatchPattern;
+ (nonnull instancetype)allHostsAndSchemesMatchPattern;
+ (nullable instancetype)matchPatternWithString:(nonnull NSString *)string;
+ (nullable instancetype)matchPatternWithScheme:(nonnull NSString *)scheme host:(nonnull NSString *)host path:(nonnull NSString *)path;
- (nullable instancetype)initWithString:(nonnull NSString *)string error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithScheme:(nonnull NSString *)scheme host:(nonnull NSString *)host path:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull string;
@property (readonly, copy, nonatomic, nullable) NSString *scheme;
@property (readonly, copy, nonatomic, nullable) NSString *host;
@property (readonly, copy, nonatomic, nullable) NSString *path;
@property (readonly, nonatomic) BOOL matchesAllURLs;
@property (readonly, nonatomic) BOOL matchesAllHosts;
- (BOOL)matchesURL:(nullable NSURL *)url __attribute__((swift_name("matches(_:)")));
- (BOOL)matchesURL:(nullable NSURL *)url options:(WKWebExtensionMatchPatternOptions)options __attribute__((swift_name("matches(_:options:)")));
- (BOOL)matchesPattern:(nullable WKWebExtensionMatchPattern *)pattern __attribute__((swift_name("matches(_:)")));
- (BOOL)matchesPattern:(nullable WKWebExtensionMatchPattern *)pattern options:(WKWebExtensionMatchPatternOptions)options __attribute__((swift_name("matches(_:options:)")));
@end

#ifdef __cplusplus
}
#endif
