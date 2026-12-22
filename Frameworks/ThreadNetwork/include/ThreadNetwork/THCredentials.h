#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0))
@interface THCredentials : NSObject <NSSecureCoding>
@property (readonly, nonatomic, nullable) NSString *networkName;
@property (readonly, nonatomic, nullable) NSData *extendedPANID;
@property (readonly, nonatomic, nullable) NSData *borderAgentID;
@property (readonly, nonatomic, nullable) NSData *activeOperationalDataSet;
@property (readonly, nonatomic, nullable) NSData *networkKey;
@property (readonly, nonatomic, nullable) NSData *PSKC;
@property (nonatomic) uint8_t channel;
@property (readonly, nonatomic, nullable) NSData *panID;
@property (readonly, nonatomic, nullable) NSDate *creationDate;
@property (readonly, nonatomic, nullable) NSDate *lastModificationDate;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
