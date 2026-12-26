/* Ends of a channel between threads or processes, served by a run loop. See
 * NSPort in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_PORT_H
#define _SYSROOT_NS_PORT_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRunLoop.h>

@class NSData, NSDate, NSMutableArray, NSPortMessage, NSString;
@protocol NSMachPortDelegate, NSPortDelegate;

NS_ASSUME_NONNULL_BEGIN

typedef int NSSocketNativeHandle NS_SWIFT_NAME(SocketNativeHandle);

FOUNDATION_EXPORT const NSNotificationName NSPortDidBecomeInvalidNotification
    __attribute__((__swift_name__("Port.didBecomeInvalidNotification")));

FOUNDATION_EXPORT NS_SWIFT_NAME(Port)
@interface NSPort : NSObject <NSCopying, NSCoding>

/* A new Mach port. */
+ (NSPort *)port;
- (void)invalidate;
@property (readonly, getter=isValid) BOOL valid;

/* The delegate is not kept. */
- (void)setDelegate:(nullable id<NSPortDelegate>)delegate;
- (nullable id<NSPortDelegate>)delegate;
- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;

/* Sending data and ports, by way of NSPortMessage. */
@property (readonly) NSUInteger reservedSpaceLength;
- (BOOL)sendBeforeDate:(NSDate *)limit
            components:(nullable NSMutableArray *)components
                  from:(nullable NSPort *)reply
              reserved:(NSUInteger)header;
- (BOOL)sendBeforeDate:(NSDate *)limit
                 msgid:(NSUInteger)identifier
            components:(nullable NSMutableArray *)components
                  from:(nullable NSPort *)reply
              reserved:(NSUInteger)header;

@end

NS_SWIFT_NAME(PortDelegate)
@protocol NSPortDelegate <NSObject>
@optional
- (void)handlePortMessage:(NSPortMessage *)message;
@end

/* What is let go with the object. */
typedef NS_OPTIONS(NSUInteger, NSMachPortOptions) {
    NSMachPortDeallocateNone = 0,
    NSMachPortDeallocateSendRight = 1UL << 0,
    NSMachPortDeallocateReceiveRight = 1UL << 1
} NS_SWIFT_NAME(NSMachPort.Options);

/* A port of the kernel's, */
FOUNDATION_EXPORT NS_AUTOMATED_REFCOUNT_WEAK_UNAVAILABLE
@interface NSMachPort : NSPort

+ (NSPort *)portWithMachPort:(uint32_t)port;
+ (NSPort *)portWithMachPort:(uint32_t)port options:(NSMachPortOptions)options;
- (instancetype)initWithMachPort:(uint32_t)port NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithMachPort:(uint32_t)port options:(NSMachPortOptions)options NS_DESIGNATED_INITIALIZER;
@property (readonly) uint32_t machPort;

- (void)setDelegate:(nullable id<NSMachPortDelegate>)delegate;
- (nullable id<NSMachPortDelegate>)delegate;
- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;

@end

@protocol NSMachPortDelegate <NSPortDelegate>
@optional
/* The message as it came, from its mach_msg_header_t on. */
- (void)handleMachMessage:(void *)message;
@end

/* one within this machine, */
FOUNDATION_EXPORT NS_AUTOMATED_REFCOUNT_WEAK_UNAVAILABLE NS_SWIFT_NAME(MessagePort)
@interface NSMessagePort : NSPort
@end

/* and a socket. */
FOUNDATION_EXPORT NS_SWIFT_NAME(SocketPort)
@interface NSSocketPort : NSPort

/* Listening, on any port if none is said. */
- (instancetype)init;
- (nullable instancetype)initWithTCPPort:(unsigned short)port;
- (nullable instancetype)initWithProtocolFamily:(int)family
                                     socketType:(int)type
                                       protocol:(int)protocol
                                        address:(NSData *)address NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithProtocolFamily:(int)family
                                     socketType:(int)type
                                       protocol:(int)protocol
                                         socket:(NSSocketNativeHandle)socket NS_DESIGNATED_INITIALIZER;

/* To a listener, on this machine if no host is said. */
- (nullable instancetype)initRemoteWithTCPPort:(unsigned short)port host:(nullable NSString *)host;
- (instancetype)initRemoteWithProtocolFamily:(int)family
                                  socketType:(int)type
                                    protocol:(int)protocol
                                     address:(NSData *)address NS_DESIGNATED_INITIALIZER;

/* As socket(2) and bind(2) have them. */
@property (readonly) int protocolFamily;
@property (readonly) int socketType;
@property (readonly) int protocol;
@property (readonly, copy) NSData *address;
@property (readonly) NSSocketNativeHandle socket;

@end

NS_ASSUME_NONNULL_END

#endif
