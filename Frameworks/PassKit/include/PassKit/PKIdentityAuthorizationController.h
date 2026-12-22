#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class PKIdentityDocument;
@class PKIdentityRequest;
@protocol PKIdentityDocumentDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface PKIdentityAuthorizationController : NSObject
- (void)checkCanRequestDocument:(nonnull id<PKIdentityDocumentDescriptor>)descriptor completion:(nonnull void (^)(BOOL))completion __attribute__((swift_async_name("canRequestDocument(_:)")));
- (void)requestDocument:(nonnull PKIdentityRequest *)request completion:(nonnull void (^)(PKIdentityDocument * _Nullable __strong, NSError * _Nullable))completion;
- (void)cancelRequest;
@end

#ifdef __cplusplus
}
#endif
