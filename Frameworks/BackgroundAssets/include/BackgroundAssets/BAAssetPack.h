#pragma once
#include <os/availability.h>

NS_HEADER_AUDIT_BEGIN(nullability, sendability)

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Files that are downloaded together.
API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private))
@interface BAAssetPack : NSObject
/// What tells the pack from others.
@property (readonly, copy) NSString *identifier NS_SWIFT_NAME(id) __attribute__((swift_name("id")));
/// How many bytes are downloaded.
@property (readonly, assign) NSInteger downloadSize;
/// The number of the version. Later ones are higher.
@property (readonly, assign) NSInteger version;
/// The language that the pack is for, or nil if it is for all.
@property (readonly, copy, nullable) NSString *language __attribute__((swift_name("languageID"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
/// What the program's makers added to the pack.
@property (readonly, copy, nullable) NSData *userInfo;
/// Not for programs.
- (null_unspecified instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (null_unspecified instancetype)new __attribute__((unavailable));
/// Makes a download of the pack.
- (nonnull BADownload *)download;
/// Makes a download of the pack that fits a request, which may be essential.
- (nonnull BADownload *)downloadForContentRequest:(BAContentRequest)contentRequest;
@end

#endif

#ifdef __cplusplus
}
#endif

NS_HEADER_AUDIT_END(nullability, sendability)
