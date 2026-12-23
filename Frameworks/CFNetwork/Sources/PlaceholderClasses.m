// Placeholder bodies for the classes that have none yet: hosts, Bonjour services and NSURLDownload.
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

@implementation NSHost
+ (nonnull instancetype)currentHost { Stop(__func__); }
+ (nonnull instancetype)hostWithName:(nullable NSString *)name { Stop(__func__); }
+ (nonnull instancetype)hostWithAddress:(nonnull NSString *)address { Stop(__func__); }
- (BOOL)isEqualToHost:(nonnull NSHost *)aHost { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSArray<NSString *> *)names { Stop(__func__); }
- (NSString *)address { Stop(__func__); }
- (NSArray<NSString *> *)addresses { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
+ (void)setHostCacheEnabled:(BOOL)flag { Stop(__func__); }
+ (BOOL)isHostCacheEnabled { Stop(__func__); }
+ (void)flushHostCache { Stop(__func__); }
@end

@implementation NSNetService
- (nonnull instancetype)initWithDomain:(nonnull NSString *)domain type:(nonnull NSString *)type name:(nonnull NSString *)name port:(int)port { Stop(__func__); }
- (nonnull instancetype)initWithDomain:(nonnull NSString *)domain type:(nonnull NSString *)type name:(nonnull NSString *)name { Stop(__func__); }
- (void)scheduleInRunLoop:(nonnull NSRunLoop *)aRunLoop forMode:(nonnull NSRunLoopMode)mode { Stop(__func__); }
- (void)removeFromRunLoop:(nonnull NSRunLoop *)aRunLoop forMode:(nonnull NSRunLoopMode)mode { Stop(__func__); }
- (id<NSNetServiceDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<NSNetServiceDelegate>)value { Stop(__func__); }
- (BOOL)includesPeerToPeer { Stop(__func__); }
- (void)setIncludesPeerToPeer:(BOOL)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
- (NSString *)domain { Stop(__func__); }
- (NSString *)hostName { Stop(__func__); }
- (NSArray<NSData *> *)addresses { Stop(__func__); }
- (NSInteger)port { Stop(__func__); }
- (void)publish { Stop(__func__); }
- (void)publishWithOptions:(NSNetServiceOptions)options { Stop(__func__); }
- (void)resolve { Stop(__func__); }
- (void)stop { Stop(__func__); }
+ (nonnull NSDictionary<NSString *,NSData *> *)dictionaryFromTXTRecordData:(nonnull NSData *)txtData { Stop(__func__); }
+ (nonnull NSData *)dataFromTXTRecordDictionary:(nonnull NSDictionary<NSString *,NSData *> *)txtDictionary { Stop(__func__); }
- (void)resolveWithTimeout:(NSTimeInterval)timeout { Stop(__func__); }
- (BOOL)getInputStream:(out NSInputStream * _Nullable * _Nullable)inputStream outputStream:(out NSOutputStream * _Nullable * _Nullable)outputStream { Stop(__func__); }
- (BOOL)setTXTRecordData:(nullable NSData *)recordData { Stop(__func__); }
- (nullable NSData *)TXTRecordData { Stop(__func__); }
- (void)startMonitoring { Stop(__func__); }
- (void)stopMonitoring { Stop(__func__); }
@end

@implementation NSNetServiceBrowser
- (nonnull instancetype)init { Stop(__func__); }
- (id<NSNetServiceBrowserDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<NSNetServiceBrowserDelegate>)value { Stop(__func__); }
- (BOOL)includesPeerToPeer { Stop(__func__); }
- (void)setIncludesPeerToPeer:(BOOL)value { Stop(__func__); }
- (void)scheduleInRunLoop:(nonnull NSRunLoop *)aRunLoop forMode:(nonnull NSRunLoopMode)mode { Stop(__func__); }
- (void)removeFromRunLoop:(nonnull NSRunLoop *)aRunLoop forMode:(nonnull NSRunLoopMode)mode { Stop(__func__); }
- (void)searchForBrowsableDomains { Stop(__func__); }
- (void)searchForRegistrationDomains { Stop(__func__); }
- (void)searchForServicesOfType:(nonnull NSString *)type inDomain:(nonnull NSString *)domainString { Stop(__func__); }
- (void)stop { Stop(__func__); }
@end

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
