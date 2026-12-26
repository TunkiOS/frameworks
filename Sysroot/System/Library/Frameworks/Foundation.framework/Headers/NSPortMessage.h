/* What is sent from one port to another. See NSPortMessage in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_PORTMESSAGE_H
#define _SYSROOT_NS_PORTMESSAGE_H

#include <Foundation/NSObject.h>

@class NSArray, NSDate, NSPort;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_NAME(PortMessage)
@interface NSPortMessage : NSObject

/* The components are data and ports. */
- (instancetype)initWithSendPort:(nullable NSPort *)destination
                     receivePort:(nullable NSPort *)reply
                      components:(nullable NSArray *)components NS_DESIGNATED_INITIALIZER;
@property (nullable, readonly, copy) NSArray *components;
@property (nullable, readonly, retain) NSPort *sendPort;
@property (nullable, readonly, retain) NSPort *receivePort;
@property uint32_t msgid;
- (BOOL)sendBeforeDate:(NSDate *)limit;

@end

NS_ASSUME_NONNULL_END

#endif
