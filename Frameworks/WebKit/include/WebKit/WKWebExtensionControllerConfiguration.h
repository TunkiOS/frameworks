#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKWebViewConfiguration;
@class WKWebsiteDataStore;
@class WKWebExtensionController;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtensionController.Configuration")))
@interface WKWebExtensionControllerConfiguration : NSObject <NSSecureCoding, NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)defaultConfiguration;
+ (nonnull instancetype)nonPersistentConfiguration;
+ (nonnull instancetype)configurationWithIdentifier:(nonnull NSUUID *)identifier;
@property (readonly, getter=isPersistent, nonatomic) BOOL persistent;
@property (readonly, copy, nonatomic, nullable) NSUUID *identifier;
@property (copy, nonatomic, null_resettable) WKWebViewConfiguration *webViewConfiguration;
@property (retain, nonatomic, null_resettable) WKWebsiteDataStore *defaultWebsiteDataStore;
@end

#ifdef __cplusplus
}
#endif
