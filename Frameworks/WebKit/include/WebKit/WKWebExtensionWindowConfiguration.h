#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebExtensionWindow.h>

@protocol WKWebExtensionTab;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.WindowConfiguration")))
@interface WKWebExtensionWindowConfiguration : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) WKWebExtensionWindowType windowType;
@property (readonly, nonatomic) WKWebExtensionWindowState windowState;
@property (readonly, nonatomic) CGRect frame;
@property (readonly, copy, nonatomic) NSArray<NSURL *> * _Nonnull tabURLs;
@property (readonly, copy, nonatomic) NSArray<id<WKWebExtensionTab>> * _Nonnull tabs;
@property (readonly, nonatomic) BOOL shouldBeFocused;
@property (readonly, nonatomic) BOOL shouldBePrivate;
@end

#ifdef __cplusplus
}
#endif
