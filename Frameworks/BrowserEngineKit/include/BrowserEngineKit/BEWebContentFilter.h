#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BEMacros.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) BEWebContentFilterPermissionDecision : NSInteger;
typedef enum BEWebContentFilterPermissionDecision BEWebContentFilterPermissionDecision;

enum __attribute__((swift_name("BEWebContentFilter.PermissionDecision"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos) BEWebContentFilterPermissionDecision : NSInteger {
    BEWebContentFilterPermissionDecisionError,
    BEWebContentFilterPermissionDecisionAllowed,
    BEWebContentFilterPermissionDecisionDenied,
    BEWebContentFilterPermissionDecisionPending
};

API_AVAILABLE(ios(26.2)) API_UNAVAILABLE(macos, watchos, tvos, visionos) __attribute__((visibility("default")))
@interface BEWebContentFilter : NSObject
@property (readonly, class) BOOL shouldEvaluateURLs;
- (void)evaluateURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(BOOL, NSData * _Nullable))completionHandler;
- (void)evaluateURL:(nonnull NSURL *)url mainFrameURL:(nonnull NSURL *)mainFrameURL isMainFrame:(BOOL)isMainFrame completionHandler:(nonnull void (^)(BOOL, NSData * _Nullable))completionHandler API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos);
- (void)allowURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
