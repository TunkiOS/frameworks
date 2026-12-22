#pragma once
#include <os/availability.h>
#import <MailKit/MEEmailAddress.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEOutgoingMessageEncodingStatus : NSObject <NSSecureCoding>
@property (readonly, assign, nonatomic) BOOL canSign;
@property (readonly, assign, nonatomic) BOOL canEncrypt;
@property (readonly, copy, nonatomic, nullable) NSError *securityError;
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull addressesFailingEncryption;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCanSign:(BOOL)canSign canEncrypt:(BOOL)canEncrypt securityError:(nullable NSError *)securityError addressesFailingEncryption:(nonnull NSArray<MEEmailAddress *> *)addressesFailingEncryption;
@end

#ifdef __cplusplus
}
#endif
