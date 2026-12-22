#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@class WKWebExtensionContext;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.Command")))
@interface WKWebExtensionCommand : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, weak) WKWebExtensionContext * _Nullable webExtensionContext;
@property (readonly, copy, nonatomic) NSString *identifier NS_SWIFT_NAME(id) __attribute__((swift_name("id")));
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
@property (copy, nonatomic, nullable) NSString *activationKey;
@property (nonatomic) NSEventModifierFlags modifierFlags;
@property (readonly, copy, nonatomic) NSMenuItem * _Nonnull menuItem;
@end

#ifdef __cplusplus
}
#endif
