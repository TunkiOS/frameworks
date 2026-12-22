#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEMessageSigner;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEMessageSecurityInformation : NSObject <NSSecureCoding>
@property (readonly, nonatomic, strong) NSArray<MEMessageSigner *> * _Nonnull signers;
@property (readonly, assign, nonatomic) BOOL isEncrypted;
@property (readonly, nonatomic, strong, nullable) NSError *signingError;
@property (readonly, nonatomic, strong, nullable) NSError *encryptionError;
@property (readonly, assign, nonatomic) BOOL shouldBlockRemoteContent;
@property (readonly, nonatomic, strong, nullable) NSString *localizedRemoteContentBlockingReason;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithSigners:(nonnull NSArray<MEMessageSigner *> *)signers isEncrypted:(BOOL)isEncrypted signingError:(nullable NSError *)signingError encryptionError:(nullable NSError *)encryptionError;
- (nonnull instancetype)initWithSigners:(nonnull NSArray<MEMessageSigner *> *)signers isEncrypted:(BOOL)isEncrypted signingError:(nullable NSError *)signingError encryptionError:(nullable NSError *)encryptionError shouldBlockRemoteContent:(BOOL)shouldBlockRemoteContent localizedRemoteContentBlockingReason:(nullable NSString *)localizedRemoteContentBlockingReason;
@end

#ifdef __cplusplus
}
#endif
