/* What a server answers, apart from the data. See NSURLResponse and
 * NSHTTPURLResponse in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLRESPONSE_H
#define _SYSROOT_NS_URLRESPONSE_H

#include <Foundation/NSObject.h>

@class NSDictionary<KeyType, ObjectType>, NSHTTPURLResponseInternal, NSString, NSURL, NSURLResponseInternal;

NS_ASSUME_NONNULL_BEGIN

/* The length of an answer that did not say. */
#define NSURLResponseUnknownLength ((long long)-1)

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLResponse)
@interface NSURLResponse : NSObject <NSSecureCoding, NSCopying>
{
@package
    /* What the framework that implements the class keeps. */
    NSURLResponseInternal *_internal;
}

- (instancetype)initWithURL:(NSURL *)url
                   MIMEType:(nullable NSString *)type
      expectedContentLength:(NSInteger)length
           textEncodingName:(nullable NSString *)encoding NS_DESIGNATED_INITIALIZER;

@property (nullable, readonly, copy) NSURL *URL;
@property (nullable, readonly, copy) NSString *MIMEType;
@property (nullable, readonly, copy) NSString *textEncodingName;
@property (nullable, readonly, copy) NSString *suggestedFilename;
@property (readonly) long long expectedContentLength;

@end

/* With a status and headers (RFC 9110). */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(HTTPURLResponse)
@interface NSHTTPURLResponse : NSURLResponse
{
@package
    /* What the framework that implements the class keeps. */
    NSHTTPURLResponseInternal *_httpInternal;
}

- (nullable instancetype)initWithURL:(NSURL *)url
                          statusCode:(NSInteger)status
                         HTTPVersion:(nullable NSString *)version
                        headerFields:(nullable NSDictionary<NSString *, NSString *> *)fields;

@property (readonly) NSInteger statusCode;
@property (readonly, copy) NSDictionary *allHeaderFields;
/* Whatever the case of the header's name. */
- (nullable NSString *)valueForHTTPHeaderField:(NSString *)field;

+ (NSString *)localizedStringForStatusCode:(NSInteger)status;

@end

NS_ASSUME_NONNULL_END

#endif
