#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKHTTPCookieStore;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKCookiePolicy : NSInteger;
typedef enum WKCookiePolicy WKCookiePolicy;

enum __attribute__((swift_name("WKHTTPCookieStore.CookiePolicy"))) API_AVAILABLE(macos(14.0), ios(17.0)) WKCookiePolicy : NSInteger {
    WKCookiePolicyAllow,
    WKCookiePolicyDisallow
};

API_AVAILABLE(ios(11.0), macos(10.13))
@protocol WKHTTPCookieStoreObserver <NSObject>
@optional
- (void)cookiesDidChangeInCookieStore:(nonnull WKHTTPCookieStore *)cookieStore;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0)) __attribute__((swift_attr("@MainActor")))
@interface WKHTTPCookieStore : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (void)getAllCookies:(nonnull void (^)(NSArray<NSHTTPCookie *> * _Nonnull))completionHandler;
- (void)getCookiesForURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NSArray<NSHTTPCookie *> * _Nonnull))completionHandler __attribute__((swift_name("getCookies(for:completionHandler:)"))) __attribute__((swift_async_name("cookies(for:)"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0));
- (void)setCookie:(nonnull NSHTTPCookie *)cookie completionHandler:(void (^ _Nullable)(void))completionHandler;
- (void)setCookies:(nonnull NSArray<NSHTTPCookie *> *)cookies completionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0));
- (void)deleteCookie:(nonnull NSHTTPCookie *)cookie completionHandler:(void (^ _Nullable)(void))completionHandler __attribute__((swift_async_name("deleteCookie(_:)")));
- (void)addObserver:(nonnull id<WKHTTPCookieStoreObserver>)observer;
- (void)removeObserver:(nonnull id<WKHTTPCookieStoreObserver>)observer;
- (void)setCookiePolicy:(WKCookiePolicy)policy completionHandler:(void (^ _Nullable)(void))completionHandler API_AVAILABLE(macos(14.0), ios(17.0));
- (void)getCookiePolicy:(nonnull void (^)(WKCookiePolicy))completionHandler __attribute__((swift_async_name("getter:cookiePolicy()"))) API_AVAILABLE(macos(14.0), ios(17.0));
@end

#ifdef __cplusplus
}
#endif
