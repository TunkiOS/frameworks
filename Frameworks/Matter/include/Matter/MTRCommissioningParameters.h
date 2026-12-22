#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRBaseDevice.h>
#import <Matter/MTRDefines.h>

@protocol MTRDeviceAttestationDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRCommissioningParameters : NSObject
@property (copy, nonatomic, nullable) NSData *csrNonce API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (copy, nonatomic, nullable) NSData *attestationNonce;
@property (copy, nonatomic, nullable) NSData *wifiSSID;
@property (copy, nonatomic, nullable) NSData *wifiCredentials;
@property (copy, nonatomic, nullable) NSData *threadOperationalDataset;
@property (nonatomic, strong, nullable) id<MTRDeviceAttestationDelegate> deviceAttestationDelegate;
@property (copy, nonatomic, nullable) NSNumber *failSafeTimeout API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (assign, nonatomic) BOOL skipCommissioningComplete API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (copy, nonatomic, nullable) NSString *countryCode API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (assign, nonatomic) BOOL readEndpointInformation API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
@property (copy, nonatomic, nullable) NSNumber *acceptedTermsAndConditions __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSNumber *acceptedTermsAndConditionsVersion __attribute__((unavailable)) API_AVAILABLE(ios(16.1), macos(13.0), tvos(16.1), watchos(9.1));
@property (copy, nonatomic, nullable) NSArray<MTRAttributeRequestPath *> *extraAttributesToRead API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2));
@property (assign, nonatomic) BOOL forceWiFiScan API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2));
@property (assign, nonatomic) BOOL forceThreadScan API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2));
@end

@interface MTRCommissioningParameters(Deprecated)
@property (copy, nonatomic, nullable) NSData *CSRNonce API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@property (copy, nonatomic, nullable) NSNumber *failSafeExpiryTimeoutSecs API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
@end

#ifdef __cplusplus
}
#endif
