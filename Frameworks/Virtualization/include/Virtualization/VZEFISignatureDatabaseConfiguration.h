#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZEFISignatureList;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZEFISignatureDatabaseConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithKeyExchangeKeys:(nonnull NSArray<VZEFISignatureList *> *)keyExchangeKeys dbSignatures:(nonnull NSArray<VZEFISignatureList *> *)dbSignatures dbxSignatures:(nonnull NSArray<VZEFISignatureList *> *)dbxSignatures __attribute__((objc_designated_initializer));
@property (readonly, copy) NSArray<VZEFISignatureList *> * _Nonnull keyExchangeKeys;
@property (readonly, copy) NSArray<VZEFISignatureList *> * _Nonnull dbSignatures;
@property (readonly, copy) NSArray<VZEFISignatureList *> * _Nonnull dbxSignatures;
@end

#ifdef __cplusplus
}
#endif
