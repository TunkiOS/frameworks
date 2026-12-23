// What the Objective-C classes and the C types of Bonjour share.
#import "Objects.h"
#import <dns_sd.h>

NS_ASSUME_NONNULL_BEGIN

/// The queue on which the daemon answers. Nothing of the program's runs on it. It has itself as a key of dispatch_get_specific().
extern HIDDEN dispatch_queue_t CFNServiceQueue(void);

/// What was asked of the daemon, with its answers. The handlers run on CFNServiceQueue(), and never after `cancel`.
HIDDEN @interface CFNServiceRequest : NSObject {
@public
    void (^_Nullable registered)(DNSServiceErrorType error, NSString *name, NSString *domain);
    void (^_Nullable resolved)(DNSServiceErrorType error, NSString *host, NSInteger port, NSData *text, uint32_t interface);
    void (^_Nullable addressed)(BOOL isAdded, NSData *_Nullable address, BOOL hasMore);
    void (^_Nullable texted)(NSData *text);
    /// A service, or a domain with an empty name and type.
    void (^_Nullable found)(DNSServiceErrorType error, BOOL isAdded, BOOL hasMore, uint32_t interface, NSArray<NSString *> *item);
    /// Of a resolution, on CFNServiceQueue().
    NSString *_Nullable host;
    NSInteger port;
    NSData *_Nullable text;
    NSMutableArray<NSData *> *addresses;
    BOOL wasTold;
    /// Of a search for domains: the one that the daemon would take.
    NSString *_Nullable defaultDomain;
}
/// Asks something. The block fills in the reference, with this object as the context of the callback.
- (DNSServiceErrorType)start:(DNSServiceErrorType (^)(DNSServiceRef _Nullable *_Nonnull reference, void *context))ask;
/// These ask, each by its handler above. They are called on CFNServiceQueue().
- (DNSServiceErrorType)registerName:(NSString *)name type:(NSString *)type domain:(NSString *)domain port:(NSInteger)number text:(nullable NSData *)record flags:(DNSServiceFlags)flags;
- (DNSServiceErrorType)watchTextOf:(NSString *)name type:(NSString *)type domain:(NSString *)domain;
- (DNSServiceErrorType)searchForDomains:(DNSServiceFlags)flags;
- (DNSServiceErrorType)searchForType:(NSString *)type domain:(NSString *)domain flags:(DNSServiceFlags)flags;
- (DNSServiceErrorType)updateText:(NSData *)text;
/// Listens on a port, or any if it is 0, and returns the port, or 0 with the error in errno.
- (int)listenOn:(int)wanted accepted:(void (^)(int connection))accepted;
- (void)cancel;
@end

@interface NSNetService ()
/// Asks for the host of a service, and then for the host's addresses. The answers come on CFNServiceQueue().
+ (DNSServiceErrorType)resolve:(NSString *)name type:(NSString *)type domain:(NSString *)domain flags:(DNSServiceFlags)flags request:(CFNServiceRequest *)request
                        answer:(void (^)(DNSServiceErrorType error, NSString *_Nullable host, NSInteger port, NSData *_Nullable text, NSArray<NSData *> *_Nullable addresses))answer;
@end

NS_ASSUME_NONNULL_END
