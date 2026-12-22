#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <TargetConditionals.h>

@class NSWindow;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4), ios(18.4), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos)
@interface SFCertificatePresentation : NSObject
- (nonnull instancetype)initWithTrust:(nonnull SecTrustRef)trust __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)presentSheetInWindow:(nonnull NSWindow *)window dismissHandler:(nullable void (^)(void))dismissHandler;
- (void)dismissSheet;
@property (readonly, assign, nonatomic) SecTrustRef _Nonnull trust;
@property (copy, nonatomic, nullable) NSString *title;
@property (copy, nonatomic, nullable) NSString *message;
@property (copy, nonatomic, nullable) NSURL *helpURL;
@end

#ifdef __cplusplus
}
#endif
