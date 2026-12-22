#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTRDiscoveryCapabilities : NSUInteger;
typedef enum MTRDiscoveryCapabilities MTRDiscoveryCapabilities;

enum MTRDiscoveryCapabilities : NSUInteger {
    MTRDiscoveryCapabilitiesUnknown = 0,
    MTRDiscoveryCapabilitiesNone __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)) = 0,
    MTRDiscoveryCapabilitiesSoftAP = 1 << 0,
    MTRDiscoveryCapabilitiesBLE = 1 << 1,
    MTRDiscoveryCapabilitiesOnNetwork = 1 << 2,
    MTRDiscoveryCapabilitiesNFC __attribute__((visibility("default"))) __attribute__((unavailable)) = 1 << 4,
    MTRDiscoveryCapabilitiesAllMask = MTRDiscoveryCapabilitiesSoftAP | MTRDiscoveryCapabilitiesBLE | MTRDiscoveryCapabilitiesOnNetwork
};
enum __attribute__((enum_extensibility(open))) MTRCommissioningFlow : NSUInteger;
typedef enum MTRCommissioningFlow MTRCommissioningFlow;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1)) MTRCommissioningFlow : NSUInteger {
    MTRCommissioningFlowStandard = 0,
    MTRCommissioningFlowUserActionRequired = 1,
    MTRCommissioningFlowCustom = 2,
    MTRCommissioningFlowInvalid __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6)) = 3
};
enum __attribute__((enum_extensibility(open))) MTROptionalQRCodeInfoType : NSUInteger;
typedef enum MTROptionalQRCodeInfoType MTROptionalQRCodeInfoType;

enum MTROptionalQRCodeInfoType : NSUInteger {
    MTROptionalQRCodeInfoTypeUnknown __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4)),
    MTROptionalQRCodeInfoTypeString,
    MTROptionalQRCodeInfoTypeInt32
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTROptionalQRCodeInfo : NSObject
- (nonnull instancetype)initWithTag:(nonnull NSNumber *)tag stringValue:(nonnull NSString *)value __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (nonnull instancetype)initWithTag:(nonnull NSNumber *)tag int32Value:(int32_t)value __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@property (readonly, assign, nonatomic) MTROptionalQRCodeInfoType type API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (readonly, copy, nonatomic) NSNumber * _Nonnull tag;
@property (readonly, copy, nonatomic, nullable) NSNumber *integerValue;
@property (readonly, copy, nonatomic, nullable) NSString *stringValue;
@end

API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6))
@interface MTROptionalQRCodeInfo() <NSCopying>
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRSetupPayload : NSObject <NSSecureCoding>
- (nullable instancetype)initWithPayload:(nonnull NSString *)payload __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@property (readonly, getter=isConcatenated, assign, nonatomic) BOOL concatenated API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2));
@property (nonatomic, strong) NSArray<MTRSetupPayload *> * _Nonnull subPayloads API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2));
@property (copy, nonatomic) NSNumber * _Nonnull version;
@property (copy, nonatomic) NSNumber * _Nonnull vendorID;
@property (copy, nonatomic) NSNumber * _Nonnull productID;
@property (assign, nonatomic) MTRCommissioningFlow commissioningFlow;
@property (assign, nonatomic) MTRDiscoveryCapabilities discoveryCapabilities API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic) NSNumber * _Nonnull discriminator;
@property (assign, nonatomic) BOOL hasShortDiscriminator;
@property (copy, nonatomic) NSNumber * _Nonnull setupPasscode API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSString *serialNumber;
@property (readonly, copy, nonatomic) NSArray<MTROptionalQRCodeInfo *> * _Nonnull vendorElements API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
- (nullable MTROptionalQRCodeInfo *)vendorElementWithTag:(nonnull NSNumber *)tag __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (void)removeVendorElementWithTag:(nonnull NSNumber *)tag __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (void)addOrReplaceVendorElement:(nonnull MTROptionalQRCodeInfo *)element __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
+ (NSUInteger)generateRandomPIN __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 18.4), macos(13.0, 15.4), watchos(9.1, 11.4), tvos(16.1, 18.4));
+ (nonnull NSNumber *)generateRandomSetupPasscode __attribute__((visibility("default"))) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
- (nonnull instancetype)initWithSetupPasscode:(nonnull NSNumber *)setupPasscode discriminator:(nonnull NSNumber *)discriminator __attribute__((visibility("default"))) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
- (nullable NSString *)manualEntryCode;
- (NSString * _Nullable)qrCodeString __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
+ (BOOL)isValidSetupPasscode:(nonnull NSNumber *)setupPasscode __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6))
@interface MTRSetupPayload() <NSCopying>
@end

@interface MTROptionalQRCodeInfo(Deprecated)
- (nonnull instancetype)init __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6));
@property (copy, nonatomic) NSNumber * _Nonnull infoType API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (void)setType:(MTROptionalQRCodeInfoType)type __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6));
- (void)setTag:(nonnull NSNumber *)tag __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6));
- (void)setIntegerValue:(nonnull NSNumber *)integerValue __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6));
- (void)setStringValue:(nonnull NSString *)stringValue __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6));
@end

@interface MTRSetupPayload(Deprecated)
@property (copy, nonatomic, nullable) NSNumber *rendezvousInformation API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic) NSNumber * _Nonnull setUpPINCode API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nonnull instancetype)init __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
+ (nonnull instancetype)new __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
+ (MTRSetupPayload * _Nullable)setupPayloadWithOnboardingPayload:(nonnull NSString *)onboardingPayload error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.2, 17.6), macos(13.1, 14.6), watchos(9.2, 10.6), tvos(16.2, 17.6));
- (NSString * _Nullable)qrCodeString:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.2, 17.6), macos(13.1, 14.6), watchos(9.2, 10.6), tvos(16.2, 17.6));
- (NSArray<MTROptionalQRCodeInfo *> * _Nullable)getAllOptionalVendorData:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 17.6), macos(13.0, 14.6), watchos(9.1, 10.6), tvos(16.1, 17.6));
@end

#ifdef __cplusplus
}
#endif
