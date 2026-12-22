#pragma once
#include <os/availability.h>
#import <PhotosUI/PHProjectTypeDescriptionDataSource.h>

@class PHProjectInfo;
@class PHProjectExtensionContext;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13))
@protocol PHProjectExtensionController <NSObject>
@optional
@property (readonly, copy, nonatomic) NSArray<PHProjectTypeDescription *> *supportedProjectTypes API_DEPRECATED("No longer supported.", macos(10.13, 10.14));
- (nonnull id<PHProjectTypeDescriptionDataSource>)typeDescriptionDataSourceForCategory:(nonnull PHProjectCategory)category invalidator:(nonnull id<PHProjectTypeDescriptionInvalidator>)invalidator API_AVAILABLE(macos(10.14));
@required
- (void)beginProjectWithExtensionContext:(nonnull PHProjectExtensionContext *)extensionContext projectInfo:(nonnull PHProjectInfo *)projectInfo completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.13));
- (void)resumeProjectWithExtensionContext:(nonnull PHProjectExtensionContext *)extensionContext completion:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(10.13));
- (void)finishProjectWithCompletionHandler:(nonnull void (^)(void))completion API_AVAILABLE(macos(10.13));
@end

#ifdef __cplusplus
}
#endif
