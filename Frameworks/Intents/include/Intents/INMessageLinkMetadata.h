#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What is known of a link in a message.
API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INMessageLinkMetadata : NSObject <NSCopying, NSSecureCoding>
/// Makes one from the given parts.
- (nonnull instancetype)initWithSiteName:(nullable NSString *)siteName summary:(nullable NSString *)summary title:(nullable NSString *)title openGraphType:(nullable NSString *)openGraphType linkURL:(nullable NSURL *)linkURL __attribute__((objc_designated_initializer));
/// The site name.
@property (readwrite, copy, atomic, nullable) NSString *siteName;
/// The summary.
@property (readwrite, copy, atomic, nullable) NSString *summary;
/// Its title.
@property (readwrite, copy, atomic, nullable) NSString *title;
/// The open graph type.
@property (readwrite, copy, atomic, nullable) NSString *openGraphType;
/// The link URL.
@property (readwrite, copy, atomic, nullable) NSURL *linkURL;
@end

#ifdef __cplusplus
}
#endif
