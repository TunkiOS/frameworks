#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVBMACAddress : NSObject <NSCopying> {
@private
    uint8_t _bytes[6];
}
- (nonnull instancetype)initWithBytes:(nonnull const uint8_t *)bytes;
@property (readonly, assign) const uint8_t *bytes __attribute__((objc_returns_inner_pointer));
@property (copy) NSData * _Nonnull dataRepresentation;
@property (copy) NSString * _Nonnull stringRepresentation;
@property (getter=isMulticast, assign) BOOL multicast;
@end

#ifdef __cplusplus
}
#endif
