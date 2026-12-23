// Placeholder bodies for the class that has none yet, NSURLDownload.
#import <Foundation/Foundation.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
#pragma clang diagnostic ignored "-Wnullability"
#pragma clang diagnostic ignored "-Wmismatched-parameter-types"

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "%s is not implemented\n", name);
    abort();
}

#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
@implementation NSURLDownload
+ (BOOL)canResumeDownloadDecodedWithEncodingMIMEType:(nonnull NSString *)MIMEType { Stop(__func__); }
- (nonnull instancetype)initWithRequest:(nonnull NSURLRequest *)request delegate:(nullable id<NSURLDownloadDelegate>)delegate { Stop(__func__); }
- (nonnull instancetype)initWithResumeData:(nonnull NSData *)resumeData delegate:(nullable id<NSURLDownloadDelegate>)delegate path:(nonnull NSString *)path { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (void)setDestination:(nonnull NSString *)path allowOverwrite:(BOOL)allowOverwrite { Stop(__func__); }
- (NSURLRequest *)request { Stop(__func__); }
- (NSData *)resumeData { Stop(__func__); }
- (BOOL)deletesFileUponFailure { Stop(__func__); }
- (void)setDeletesFileUponFailure:(BOOL)value { Stop(__func__); }
@end
#endif
