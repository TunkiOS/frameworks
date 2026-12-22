#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.0))
@interface PKBarcodeEventMetadataRequest : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull deviceAccountIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull lastUsedBarcodeIdentifier;
@end

API_AVAILABLE(ios(14.0), watchos(7.0))
@interface PKBarcodeEventMetadataResponse : NSObject
- (nonnull instancetype)initWithPaymentInformation:(nonnull NSData *)paymentInformation;
@property (copy, nonatomic) NSData * _Nonnull paymentInformation;
@end

API_AVAILABLE(ios(14.0), watchos(7.0))
@interface PKBarcodeEventSignatureRequest : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull deviceAccountIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull transactionIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull barcodeIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull rawMerchantName;
@property (readonly, copy, nonatomic) NSString * _Nonnull merchantName;
@property (readonly, nonatomic, strong) NSDate * _Nonnull transactionDate;
@property (readonly, copy, nonatomic) NSString * _Nonnull currencyCode;
@property (readonly, nonatomic, strong) NSNumber * _Nonnull amount;
@property (readonly, copy, nonatomic) NSString * _Nonnull transactionStatus;
@property (readonly, copy, nonatomic) NSData * _Nonnull partialSignature;
@end

API_AVAILABLE(ios(14.0), watchos(7.0))
@interface PKBarcodeEventSignatureResponse : NSObject
- (nonnull instancetype)initWithSignedData:(nonnull NSData *)signedData;
@property (copy, nonatomic) NSData * _Nonnull signedData;
@end

enum __attribute__((enum_extensibility(open))) PKBarcodeEventConfigurationDataType : NSInteger;
typedef enum PKBarcodeEventConfigurationDataType PKBarcodeEventConfigurationDataType;

enum API_AVAILABLE(ios(14.0), watchos(7.0)) PKBarcodeEventConfigurationDataType : NSInteger {
    PKBarcodeEventConfigurationDataTypeUnknown,
    PKBarcodeEventConfigurationDataTypeSigningKeyMaterial,
    PKBarcodeEventConfigurationDataTypeSigningCertificate
};

API_AVAILABLE(ios(14.0), watchos(7.0))
@interface PKBarcodeEventConfigurationRequest : NSObject
@property (readonly, nonatomic) NSString * _Nonnull deviceAccountIdentifier;
@property (readonly, nonatomic) NSData * _Nonnull configurationData;
@property (readonly, nonatomic) PKBarcodeEventConfigurationDataType configurationDataType;
@end

#ifdef __cplusplus
}
#endif
