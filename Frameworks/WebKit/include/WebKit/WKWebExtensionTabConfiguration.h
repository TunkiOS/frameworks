#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKFoundation.h>

@protocol WKWebExtensionTab;
@protocol WKWebExtensionWindow;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_name("WKWebExtension.TabConfiguration")))
@interface WKWebExtensionTabConfiguration : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, strong, nullable) id<WKWebExtensionWindow> window;
@property (readonly, nonatomic) NSUInteger index;
@property (readonly, nonatomic, strong, nullable) id<WKWebExtensionTab> parentTab;
@property (readonly, copy, nonatomic, nullable) NSURL *url;
@property (readonly, nonatomic) BOOL shouldBeActive;
@property (readonly, nonatomic) BOOL shouldAddToSelection;
@property (readonly, nonatomic) BOOL shouldBePinned;
@property (readonly, nonatomic) BOOL shouldBeMuted;
@property (readonly, nonatomic) BOOL shouldReaderModeBeActive;
@end

#ifdef __cplusplus
}
#endif
