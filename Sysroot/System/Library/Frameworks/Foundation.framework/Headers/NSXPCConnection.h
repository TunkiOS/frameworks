/* Calling objects in another process as if they were in this one. See
 * NSXPCConnection in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_XPCCONNECTION_H
#define _SYSROOT_NS_XPCCONNECTION_H

#include <Foundation/NSCoder.h>
#include <Foundation/NSObject.h>
#include <sys/types.h>

/* The types of plain XPC. Without its header, what takes them is not
 * declared here. */
#if __has_include(<xpc/xpc.h>)
#include <xpc/xpc.h>
#define _SYSROOT_NS_HAS_XPC 1
#else
#define _SYSROOT_NS_HAS_XPC 0
#endif

@class NSError, NSSet<ObjectType>, NSString, NSXPCConnection, NSXPCInterface, NSXPCListener, NSXPCListenerEndpoint;
@protocol NSXPCListenerDelegate;

NS_ASSUME_NONNULL_BEGIN

/* What makes stand-ins for the other side's object. An error handler is
 * told of a call that will get no reply. */
@protocol NSXPCProxyCreating
- (id)remoteObjectProxy;
- (id)remoteObjectProxyWithErrorHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *error))handler;
@optional
/* Replies are waited for, and handled on the calling thread. */
- (id)synchronousRemoteObjectProxyWithErrorHandler:(void (^)(NSError *error))handler;
@end

typedef NS_OPTIONS(NSUInteger, NSXPCConnectionOptions) {
    /* The service runs as root, outside the person's session. */
    NSXPCConnectionPrivileged = 1UL << 12
} NS_SWIFT_NAME(NSXPCConnection.Options);

FOUNDATION_EXPORT
@interface NSXPCConnection : NSObject <NSXPCProxyCreating>

/* To a service in the app's bundle, one that launchd knows by name, or
 * whoever gave the endpoint. */
- (instancetype)initWithServiceName:(NSString *)name;
- (instancetype)initWithMachServiceName:(NSString *)name options:(NSXPCConnectionOptions)options;
- (instancetype)initWithListenerEndpoint:(NSXPCListenerEndpoint *)endpoint;
@property (nullable, readonly, copy) NSString *serviceName;
@property (readonly, retain) NSXPCListenerEndpoint *endpoint;

/* What this side offers, */
@property (nullable, retain) NSXPCInterface *exportedInterface;
@property (nullable, retain) id exportedObject;

/* and what the other does. */
@property (nullable, retain) NSXPCInterface *remoteObjectInterface;
@property (readonly, retain) id remoteObjectProxy;
- (id)remoteObjectProxyWithErrorHandler:(void (^)(NSError *error))handler;
- (id)synchronousRemoteObjectProxyWithErrorHandler:(void (^)(NSError *error))handler;

/* An interrupted connection may be used again; an invalid one is done. */
@property (nullable, copy) void (^interruptionHandler)(void);
@property (nullable, copy) void (^invalidationHandler)(void);

/* A connection starts suspended. */
- (void)activate;
- (void)resume;
- (void)suspend;
- (void)invalidate;
- (void)scheduleSendBarrierBlock:(void (^)(void))block;

/* Who is there, and what their code has to be signed as. */
@property (readonly) pid_t processIdentifier;
@property (readonly) uid_t effectiveUserIdentifier;
@property (readonly) gid_t effectiveGroupIdentifier;
- (void)setCodeSigningRequirement:(NSString *)requirement;

/* While an exported object is called: the caller's. */
+ (nullable NSXPCConnection *)currentConnection NS_SWIFT_UNAVAILABLE_FROM_ASYNC("read it before the first suspension");

@end

/* What takes connections. */
FOUNDATION_EXPORT
@interface NSXPCListener : NSObject

+ (NSXPCListener *)serviceListener;
+ (NSXPCListener *)anonymousListener;
- (instancetype)initWithMachServiceName:(NSString *)name NS_DESIGNATED_INITIALIZER;
@property (nullable, weak) id<NSXPCListenerDelegate> delegate;
@property (readonly, retain) NSXPCListenerEndpoint *endpoint;

- (void)activate;
- (void)resume;
- (void)suspend;
- (void)invalidate;
- (void)setConnectionCodeSigningRequirement:(NSString *)requirement;

@end

@protocol NSXPCListenerDelegate <NSObject>
@optional
/* The delegate sets the connection up and resumes it, or says no. */
- (BOOL)listener:(NSXPCListener *)listener shouldAcceptNewConnection:(NSXPCConnection *)connection;
@end

/* The methods that may be called, and what may be inside their arguments. */
FOUNDATION_EXPORT
@interface NSXPCInterface : NSObject

+ (NSXPCInterface *)interfaceWithProtocol:(Protocol *)protocol;
@property (assign) Protocol *protocol;

/* A collection's members have to be allowed class by class. */
- (void)setClasses:(NSSet<Class> *)classes forSelector:(SEL)selector argumentIndex:(NSUInteger)index ofReply:(BOOL)reply;
- (NSSet<Class> *)classesForSelector:(SEL)selector argumentIndex:(NSUInteger)index ofReply:(BOOL)reply;

/* An argument sent as a stand-in, not as a copy. */
- (void)setInterface:(NSXPCInterface *)interface forSelector:(SEL)selector argumentIndex:(NSUInteger)index ofReply:(BOOL)reply;
- (nullable NSXPCInterface *)interfaceForSelector:(SEL)selector argumentIndex:(NSUInteger)index ofReply:(BOOL)reply;

#if _SYSROOT_NS_HAS_XPC
- (void)setXPCType:(xpc_type_t)type forSelector:(SEL)selector argumentIndex:(NSUInteger)index ofReply:(BOOL)reply;
- (nullable xpc_type_t)XPCTypeForSelector:(SEL)selector argumentIndex:(NSUInteger)index ofReply:(BOOL)reply;
#endif

@end

/* A listener's address, which can itself be sent to another process. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSXPCListenerEndpoint : NSObject <NSSecureCoding>
@end

/* What the arguments are encoded with. */
FOUNDATION_EXPORT
@interface NSXPCCoder : NSCoder
#if _SYSROOT_NS_HAS_XPC
- (void)encodeXPCObject:(xpc_object_t)object forKey:(NSString *)key;
- (nullable xpc_object_t)decodeXPCObjectOfType:(xpc_type_t)type forKey:(NSString *)key;
#endif
@property (nullable, retain) id<NSObject> userInfo;
@property (nullable, readonly, strong) NSXPCConnection *connection;
@end

NS_ASSUME_NONNULL_END

#endif
