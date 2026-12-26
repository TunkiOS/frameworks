/* Services on the local network, offered and found with Bonjour. See
 * NetService in Apple's Foundation documentation, and RFC 6763. */
#ifndef _SYSROOT_NS_NETSERVICES_H
#define _SYSROOT_NS_NETSERVICES_H

#include <Foundation/NSDate.h>
#include <Foundation/NSError.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRunLoop.h>

@class NSArray<ObjectType>, NSData, NSDictionary<KeyType, ObjectType>, NSInputStream, NSNumber, NSOutputStream, NSString;
@protocol NSNetServiceBrowserDelegate, NSNetServiceDelegate;

NS_ASSUME_NONNULL_BEGIN

/* What went wrong: the delegates are given a dictionary with these two. */
FOUNDATION_EXPORT NSString *const NSNetServicesErrorCode __attribute__((__swift_name__("NetService.errorCode")));
FOUNDATION_EXPORT const NSErrorDomain NSNetServicesErrorDomain __attribute__((__swift_name__("NetService.errorDomain")));
typedef NS_ENUM(NSInteger, NSNetServicesError) {
    NSNetServicesUnknownError = -72000,
    NSNetServicesCollisionError = -72001,
    NSNetServicesNotFoundError = -72002,
    NSNetServicesActivityInProgress = -72003,
    NSNetServicesBadArgumentError = -72004,
    NSNetServicesCancelledError = -72005,
    NSNetServicesInvalidError = -72006,
    NSNetServicesTimeoutError = -72007,
    /* The app's Info.plist does not say that it looks for such services. */
    NSNetServicesMissingRequiredConfigurationError = -72008
} NS_SWIFT_NAME(NetService.ErrorCode);

typedef NS_OPTIONS(NSUInteger, NSNetServiceOptions) {
    /* Fail if the name is taken, instead of taking another; */
    NSNetServiceNoAutoRename = 1UL << 0,
    /* accept connections, and give the delegate their streams. */
    NSNetServiceListenForConnections = 1UL << 1
} NS_SWIFT_NAME(NetService.Options);

FOUNDATION_EXPORT NS_SWIFT_NAME(NetService)
@interface NSNetService : NSObject

/* One to offer, which has a port, or one to find. */
- (instancetype)initWithDomain:(NSString *)domain
                          type:(NSString *)type
                          name:(NSString *)name
                          port:(int)port NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithDomain:(NSString *)domain type:(NSString *)type name:(NSString *)name;
@property (readonly, copy) NSString *domain;
@property (readonly, copy) NSString *type;
@property (readonly, copy) NSString *name;
@property (nullable, assign) id<NSNetServiceDelegate> delegate;
@property BOOL includesPeerToPeer;

- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;

- (void)publish;
- (void)publishWithOptions:(NSNetServiceOptions)options;
- (void)resolve;
- (void)resolveWithTimeout:(NSTimeInterval)seconds;
- (void)stop;

/* What resolving finds. An address is a sockaddr. */
@property (nullable, readonly, copy) NSString *hostName;
@property (nullable, readonly, copy) NSArray<NSData *> *addresses;
@property (readonly) NSInteger port;
- (BOOL)getInputStream:(out __strong NSInputStream *_Nullable *_Nullable)input
          outputStream:(out __strong NSOutputStream *_Nullable *_Nullable)output;

/* What the service says of itself. */
- (nullable NSData *)TXTRecordData;
- (BOOL)setTXTRecordData:(nullable NSData *)data;
- (void)startMonitoring;
- (void)stopMonitoring;
+ (NSDictionary<NSString *, NSData *> *)dictionaryFromTXTRecordData:(NSData *)data;
+ (NSData *)dataFromTXTRecordDictionary:(NSDictionary<NSString *, NSData *> *)entries;

@end

FOUNDATION_EXPORT NS_SWIFT_NAME(NetServiceBrowser)
@interface NSNetServiceBrowser : NSObject

- (instancetype)init;
@property (nullable, assign) id<NSNetServiceBrowserDelegate> delegate;
@property BOOL includesPeerToPeer;

- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;

/* One search at a time, which goes on until it is stopped. */
- (void)searchForServicesOfType:(NSString *)type inDomain:(NSString *)domain;
- (void)searchForBrowsableDomains;
- (void)searchForRegistrationDomains;
- (void)stop;

@end

NS_SWIFT_NAME(NetServiceDelegate)
@protocol NSNetServiceDelegate <NSObject>
@optional
- (void)netServiceWillPublish:(NSNetService *)service;
- (void)netServiceDidPublish:(NSNetService *)service;
- (void)netService:(NSNetService *)service didNotPublish:(NSDictionary<NSString *, NSNumber *> *)error;
- (void)netServiceWillResolve:(NSNetService *)service;
- (void)netServiceDidResolveAddress:(NSNetService *)service;
- (void)netService:(NSNetService *)service didNotResolve:(NSDictionary<NSString *, NSNumber *> *)error;
- (void)netServiceDidStop:(NSNetService *)service;
- (void)netService:(NSNetService *)service didUpdateTXTRecordData:(NSData *)data;
- (void)netService:(NSNetService *)service
    didAcceptConnectionWithInputStream:(NSInputStream *)input
                          outputStream:(NSOutputStream *)output;
@end

NS_SWIFT_NAME(NetServiceBrowserDelegate)
@protocol NSNetServiceBrowserDelegate <NSObject>
@optional
- (void)netServiceBrowserWillSearch:(NSNetServiceBrowser *)browser;
- (void)netServiceBrowserDidStopSearch:(NSNetServiceBrowser *)browser;
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didNotSearch:(NSDictionary<NSString *, NSNumber *> *)error;
/* If more is coming, what shows the list may wait for it. */
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didFindService:(NSNetService *)service moreComing:(BOOL)more;
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didRemoveService:(NSNetService *)service moreComing:(BOOL)more;
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didFindDomain:(NSString *)domain moreComing:(BOOL)more;
- (void)netServiceBrowser:(NSNetServiceBrowser *)browser didRemoveDomain:(NSString *)domain moreComing:(BOOL)more;
@end

NS_ASSUME_NONNULL_END

#endif
