#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEEmailAddress;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEMessageSigner : NSObject <NSSecureCoding>
@property (readonly, copy, nonatomic) NSArray<MEEmailAddress *> * _Nonnull emailAddresses;
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
@property (readonly, nonatomic) NSData * _Nonnull context;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithEmailAddresses:(nonnull NSArray<MEEmailAddress *> *)emailAddresses signatureLabel:(nonnull NSString *)label context:(nullable NSData *)context;
@end

#ifdef __cplusplus
}
#endif
