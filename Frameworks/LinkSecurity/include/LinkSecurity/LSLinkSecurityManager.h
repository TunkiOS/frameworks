#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(27.0), macCatalyst(27.0), visionos(27.0), macos(27.0), watchos(27.0), tvos(27.0))
@interface LSLinkSecurityManager : NSObject
@property (readonly, nonatomic, strong, class) LSLinkSecurityManager * _Nonnull sharedManager;
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, assign, nonatomic) BOOL hasFlaggedURLs;
- (void)addFlaggedURL:(nonnull NSURL *)url;
- (void)addFlaggedURLs:(nonnull NSArray<NSURL *> *)urls;
- (void)checkIsFlaggedURL:(nonnull NSURL *)url completion:(nonnull void (^)(BOOL))completion __attribute__((swift_async_name("isFlaggedURL(_:)")));
@end

#ifdef __cplusplus
}
#endif
