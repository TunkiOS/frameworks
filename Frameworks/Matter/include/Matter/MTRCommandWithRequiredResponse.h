#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRBaseDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4))
@interface MTRCommandWithRequiredResponse : NSObject <NSCopying, NSSecureCoding>
@property (retain, nonatomic) MTRCommandPath * _Nonnull path;
@property (retain, nonatomic, nullable) NSDictionary<NSString *,id> *commandFields;
@property (copy, nonatomic, nullable) NSDictionary<NSNumber *,NSDictionary<NSString *,id> *> *requiredResponse;
- (nonnull instancetype)initWithPath:(nonnull MTRCommandPath *)path commandFields:(nullable NSDictionary<NSString *,id> *)commandFields requiredResponse:(nullable NSDictionary<NSNumber *,NSDictionary<NSString *,id> *> *)requiredResponse;
@end

#ifdef __cplusplus
}
#endif
