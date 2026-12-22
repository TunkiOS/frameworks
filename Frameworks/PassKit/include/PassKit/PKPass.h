#pragma once
#include <os/availability.h>
#import <PassKit/PKObject.h>
#import <PassKit/PKPass_Types.h>

@class PKPaymentPass;
@class PKSecureElementPass;
@class PKPassRelevantDate;

@interface PKPass : PKObject
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error;
@property (readonly, assign, nonatomic) PKPassType passType API_AVAILABLE(ios(8.0), macos(11.0), watchos(3.0));
@property (readonly, nonatomic, nullable) PKPaymentPass *paymentPass API_DEPRECATED("No longer supported.", ios(8.0, 100000.0), macos(11.0, 100000.0), watchos(3.0, 100000.0));
@property (readonly, nonatomic, nullable) PKSecureElementPass *secureElementPass API_AVAILABLE(ios(13.4), macos(11.0), watchos(6.2));
@property (readonly, copy, nonatomic) NSString * _Nonnull serialNumber;
@property (readonly, copy, nonatomic) NSString * _Nonnull passTypeIdentifier;
@property (readonly, copy, nonatomic, nullable) NSURL *webServiceURL;
@property (readonly, copy, nonatomic, nullable) NSString *authenticationToken;
@property (readonly, copy, nonatomic) NSString * _Nonnull localizedName;
@property (readonly, copy, nonatomic) NSString * _Nonnull localizedDescription;
@property (readonly, copy, nonatomic) NSString * _Nonnull organizationName;
@property (readonly, copy, nonatomic, nullable) NSDate *relevantDate API_DEPRECATED("No longer supported.", ios(6.0, 18.0), macos(11.0, 15.0), watchos(2.0, 11.0));
@property (readonly, copy, nonatomic) NSArray<PKPassRelevantDate *> * _Nonnull relevantDates API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0));
@property (readonly, copy, nonatomic, nullable) NSDictionary *userInfo API_AVAILABLE(ios(7.0), macos(11.0), watchos(3.0));
@property (readonly, copy, nonatomic, nullable) NSURL *passURL;
@property (readonly, getter=isRemotePass, assign, nonatomic) BOOL remotePass API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
@property (readonly, copy, nonatomic) NSString * _Nonnull deviceName API_AVAILABLE(ios(9.0), macos(11.0), watchos(3.0));
- (nullable id)localizedValueForFieldKey:(nonnull NSString *)key;
@end
