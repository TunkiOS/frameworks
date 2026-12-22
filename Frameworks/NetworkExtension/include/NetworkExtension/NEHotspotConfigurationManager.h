#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ASAccessory;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NEHotspotConfigurationEAPType : NSInteger;
typedef enum NEHotspotConfigurationEAPType NEHotspotConfigurationEAPType;

enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("NEHotspotEAPSettings.EAPType"))) NEHotspotConfigurationEAPType : NSInteger {
    NEHotspotConfigurationEAPTypeEAPTLS = 13,
    NEHotspotConfigurationEAPTypeEAPTTLS = 21,
    NEHotspotConfigurationEAPTypeEAPPEAP = 25,
    NEHotspotConfigurationEAPTypeEAPFAST = 43
};
enum __attribute__((enum_extensibility(open))) NEHotspotConfigurationTTLSInnerAuthenticationType : NSInteger;
typedef enum NEHotspotConfigurationTTLSInnerAuthenticationType NEHotspotConfigurationTTLSInnerAuthenticationType;

enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("NEHotspotEAPSettings.TTLSInnerAuthenticationType"))) NEHotspotConfigurationTTLSInnerAuthenticationType : NSInteger {
    NEHotspotConfigurationEAPTTLSInnerAuthenticationPAP = 0,
    NEHotspotConfigurationEAPTTLSInnerAuthenticationCHAP = 1,
    NEHotspotConfigurationEAPTTLSInnerAuthenticationMSCHAP = 2,
    NEHotspotConfigurationEAPTTLSInnerAuthenticationMSCHAPv2 = 3,
    NEHotspotConfigurationEAPTTLSInnerAuthenticationEAP = 4
};
enum __attribute__((enum_extensibility(open))) NEHotspotConfigurationEAPTLSVersion : NSInteger;
typedef enum NEHotspotConfigurationEAPTLSVersion NEHotspotConfigurationEAPTLSVersion;

enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos) __attribute__((swift_name("NEHotspotEAPSettings.TLSVersion"))) NEHotspotConfigurationEAPTLSVersion : NSInteger {
    NEHotspotConfigurationEAPTLSVersion_1_0 = 0,
    NEHotspotConfigurationEAPTLSVersion_1_1 = 1,
    NEHotspotConfigurationEAPTLSVersion_1_2 = 2
};

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEHotspotHS20Settings : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonnull) NSString *domainName API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (getter=isRoamingEnabled) BOOL roamingEnabled API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSArray<NSString *> *roamingConsortiumOIs API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSArray<NSString *> *naiRealmNames API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSArray<NSString *> *MCCAndMNCs API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (nonnull instancetype)initWithDomainName:(nonnull NSString *)domainName roamingEnabled:(BOOL)roamingEnabled API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface NEHotspotEAPSettings : NSObject <NSCopying, NSSecureCoding>
@property (copy) NSArray<NSNumber *> *supportedEAPTypes API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSString *username API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSString *outerIdentity API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property NEHotspotConfigurationTTLSInnerAuthenticationType ttlsInnerAuthenticationType API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSString *password API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy) NSArray<NSString *> *trustedServerNames API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (getter=isTLSClientCertificateRequired) BOOL tlsClientCertificateRequired API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property NEHotspotConfigurationEAPTLSVersion preferredTLSVersion API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (BOOL)setIdentity:(nonnull SecIdentityRef)identity API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (BOOL)setTrustedServerCertificates:(nonnull NSArray *)certificates API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface NEHotspotConfiguration : NSObject <NSCopying, NSSecureCoding>
@property (readonly) NSString * _Nonnull SSID API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly) NSString * _Nonnull SSIDPrefix API_AVAILABLE(ios(13.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property BOOL joinOnce API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property (copy) NSNumber * _Nonnull lifeTimeInDays API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property BOOL hidden API_AVAILABLE(ios(13.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (nonnull instancetype)initWithSSID:(nonnull NSString *)SSID API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (nonnull instancetype)initWithSSID:(nonnull NSString *)SSID passphrase:(nonnull NSString *)passphrase isWEP:(BOOL)isWEP API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (nonnull instancetype)initWithSSID:(nonnull NSString *)SSID eapSettings:(nonnull NEHotspotEAPSettings *)eapSettings API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (nonnull instancetype)initWithHS20Settings:(nonnull NEHotspotHS20Settings *)hs20Settings eapSettings:(nonnull NEHotspotEAPSettings *)eapSettings API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (nonnull instancetype)initWithSSIDPrefix:(nonnull NSString *)SSIDPrefix API_AVAILABLE(ios(13.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (nonnull instancetype)initWithSSIDPrefix:(nonnull NSString *)SSIDPrefix passphrase:(nonnull NSString *)passphrase isWEP:(BOOL)isWEP API_AVAILABLE(ios(13.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@end

extern NSString *const _Nonnull NEHotspotConfigurationErrorDomain API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
enum __attribute__((enum_extensibility(open))) NEHotspotConfigurationError : NSInteger;
typedef enum NEHotspotConfigurationError NEHotspotConfigurationError;

enum API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) NEHotspotConfigurationError : NSInteger {
    NEHotspotConfigurationErrorInvalid = 0,
    NEHotspotConfigurationErrorInvalidSSID = 1,
    NEHotspotConfigurationErrorInvalidWPAPassphrase = 2,
    NEHotspotConfigurationErrorInvalidWEPPassphrase = 3,
    NEHotspotConfigurationErrorInvalidEAPSettings = 4,
    NEHotspotConfigurationErrorInvalidHS20Settings = 5,
    NEHotspotConfigurationErrorInvalidHS20DomainName = 6,
    NEHotspotConfigurationErrorUserDenied = 7,
    NEHotspotConfigurationErrorInternal = 8,
    NEHotspotConfigurationErrorPending = 9,
    NEHotspotConfigurationErrorSystemConfiguration = 10,
    NEHotspotConfigurationErrorUnknown = 11,
    NEHotspotConfigurationErrorJoinOnceNotSupported = 12,
    NEHotspotConfigurationErrorAlreadyAssociated = 13,
    NEHotspotConfigurationErrorApplicationIsNotInForeground = 14,
    NEHotspotConfigurationErrorInvalidSSIDPrefix = 15,
    NEHotspotConfigurationErrorUserUnauthorized = 16,
    NEHotspotConfigurationErrorSystemDenied = 17
};

API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface NEHotspotConfigurationManager : NSObject
@property (readonly, strong, class) NEHotspotConfigurationManager * _Nonnull sharedManager;
- (void)applyConfiguration:(nonnull NEHotspotConfiguration *)configuration completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (void)removeConfigurationForSSID:(nonnull NSString *)SSID API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (void)removeConfigurationForHS20DomainName:(nonnull NSString *)domainName API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)getConfiguredSSIDsWithCompletionHandler:(nonnull void (^)(NSArray<NSString *> * _Nonnull))completionHandler API_AVAILABLE(ios(11.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
- (void)joinAccessoryHotspot:(nonnull ASAccessory *)accessory passphrase:(nonnull NSString *)passphrase completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)joinAccessoryHotspotWithoutSecurity:(nonnull ASAccessory *)accessory completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
