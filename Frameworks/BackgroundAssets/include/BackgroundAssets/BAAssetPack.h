#pragma once
#include <os/availability.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface BAAssetPack : NSObject
@property (readonly, copy) NSString *identifier NS_SWIFT_NAME(id) __attribute__((swift_name("id")));
@property (readonly, assign) NSInteger downloadSize;
@property (readonly, assign) NSInteger version;
@property (readonly, copy, nullable) NSString *language __attribute__((swift_name("languageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, copy, nullable) NSData *userInfo;
- (null_unspecified instancetype)init __attribute__((unavailable));
+ (null_unspecified instancetype)new __attribute__((unavailable));
- (nonnull BADownload *)download;
- (nonnull BADownload *)downloadForContentRequest:(BAContentRequest)contentRequest;
@end

#else
int (null_unspecified);
int (null_unspecified);
int (BADownload);
int (BADownload);
#endif

#ifdef __cplusplus
}
#endif

NS_HEADER_AUDIT_END(nullability, sendability)
