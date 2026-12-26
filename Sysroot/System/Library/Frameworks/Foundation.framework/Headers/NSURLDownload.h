/* Loading a URL into a file, before there were sessions. See NSURLDownload
 * in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLDOWNLOAD_H
#define _SYSROOT_NS_URLDOWNLOAD_H

#include <Foundation/NSObject.h>

@class NSData, NSError, NSString, NSURLAuthenticationChallenge, NSURLDownloadInternal, NSURLProtectionSpace,
    NSURLRequest, NSURLResponse;
@protocol NSURLDownloadDelegate;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSURLDownload : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSURLDownloadInternal *_internal;
}

/* It starts at once. */
- (instancetype)initWithRequest:(NSURLRequest *)request delegate:(nullable id<NSURLDownloadDelegate>)delegate;
- (void)setDestination:(NSString *)path allowOverwrite:(BOOL)overwrite;
@property (readonly, copy) NSURLRequest *request;
- (void)cancel;

/* Going on with one that stopped. */
@property (nullable, readonly, copy) NSData *resumeData;
@property BOOL deletesFileUponFailure;
+ (BOOL)canResumeDownloadDecodedWithEncodingMIMEType:(NSString *)type;
- (instancetype)initWithResumeData:(NSData *)data delegate:(nullable id<NSURLDownloadDelegate>)delegate path:(NSString *)path;

@end

@protocol NSURLDownloadDelegate <NSObject>
@optional

/* From its start to its end. */
- (void)downloadDidBegin:(NSURLDownload *)download;
- (nullable NSURLRequest *)download:(NSURLDownload *)download
                    willSendRequest:(NSURLRequest *)request
                   redirectResponse:(nullable NSURLResponse *)response;
- (void)download:(NSURLDownload *)download didReceiveResponse:(NSURLResponse *)response;
- (void)download:(NSURLDownload *)download willResumeWithResponse:(NSURLResponse *)response fromByte:(long long)offset;
- (void)download:(NSURLDownload *)download didReceiveDataOfLength:(NSUInteger)length;
- (void)downloadDidFinish:(NSURLDownload *)download;
- (void)download:(NSURLDownload *)download didFailWithError:(NSError *)error;

/* The file. */
- (void)download:(NSURLDownload *)download decideDestinationWithSuggestedFilename:(NSString *)name;
- (void)download:(NSURLDownload *)download didCreateDestination:(NSString *)path;
- (BOOL)download:(NSURLDownload *)download shouldDecodeSourceDataOfMIMEType:(NSString *)type;

/* Who is asking. */
- (BOOL)downloadShouldUseCredentialStorage:(NSURLDownload *)download;
- (BOOL)download:(NSURLDownload *)download canAuthenticateAgainstProtectionSpace:(NSURLProtectionSpace *)space;
- (void)download:(NSURLDownload *)download didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)download:(NSURLDownload *)download didCancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;

@end

NS_ASSUME_NONNULL_END

#endif
