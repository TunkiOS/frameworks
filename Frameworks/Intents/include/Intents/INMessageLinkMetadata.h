#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INMessageLinkMetadata : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithSiteName:(nullable NSString *)siteName summary:(nullable NSString *)summary title:(nullable NSString *)title openGraphType:(nullable NSString *)openGraphType linkURL:(nullable NSURL *)linkURL __attribute__((objc_designated_initializer));
@property (readwrite, copy, atomic, nullable) NSString *siteName;
@property (readwrite, copy, atomic, nullable) NSString *summary;
@property (readwrite, copy, atomic, nullable) NSString *title;
@property (readwrite, copy, atomic, nullable) NSString *openGraphType;
@property (readwrite, copy, atomic, nullable) NSURL *linkURL;
@end

#ifdef __cplusplus
}
#endif
