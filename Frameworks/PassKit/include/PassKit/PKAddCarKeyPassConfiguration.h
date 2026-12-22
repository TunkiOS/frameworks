#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKAddSecureElementPassConfiguration.h>
#import <PassKit/PKConstants.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos, tvos)
@interface PKAddCarKeyPassConfiguration : PKAddSecureElementPassConfiguration
- (nonnull instancetype)init;
@property (copy, nonatomic) NSString * _Nonnull password;
@property (assign, nonatomic) PKRadioTechnology supportedRadioTechnologies API_AVAILABLE(ios(14.5), watchos(7.3));
@property (copy, nonatomic, nullable) NSString *manufacturerIdentifier API_AVAILABLE(ios(16.0), watchos(9.0));
@property (nonatomic, strong, nullable) NSString *provisioningTemplateIdentifier API_AVAILABLE(ios(16.0), watchos(9.0));
@property (copy, nonatomic, nullable) NSString *productPlanIdentifier API_AVAILABLE(ios(26.4), watchos(26.4));
@end

#ifdef __cplusplus
}
#endif
