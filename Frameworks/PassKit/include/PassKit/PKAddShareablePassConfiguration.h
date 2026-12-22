#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKAddSecureElementPassConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos) __attribute__((swift_name("PKShareablePassMetadata.Preview")))
@interface PKShareablePassMetadataPreview : PKAddPassMetadataPreview
- (nonnull instancetype)initWithTemplateIdentifier:(nonnull NSString *)templateIdentifier;
+ (nonnull instancetype)previewWithTemplateIdentifier:(nonnull NSString *)templateIdentifier;
@property (nonatomic, strong, nullable) NSString *ownerDisplayName;
@property (readonly, nonatomic, strong, nullable) NSString *provisioningTemplateIdentifier;
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKShareablePassMetadata : NSObject
- (nullable instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier cardConfigurationIdentifier:(nonnull NSString *)cardConfigurationIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier passThumbnailImage:(nonnull CGImageRef)passThumbnailImage ownerDisplayName:(nonnull NSString *)ownerDisplayName localizedDescription:(nonnull NSString *)localizedDescription API_DEPRECATED("No longer supported.", ios(14.0, 16.0));
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier passThumbnailImage:(nonnull CGImageRef)passThumbnailImage ownerDisplayName:(nonnull NSString *)ownerDisplayName localizedDescription:(nonnull NSString *)localizedDescription accountHash:(nonnull NSString *)accountHash templateIdentifier:(nonnull NSString *)templateIdentifier relyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier requiresUnifiedAccessCapableDevice:(BOOL)requiresUnifiedAccessCapableDevice API_DEPRECATED("No longer supported.", ios(15.0, 16.0));
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier cardTemplateIdentifier:(nonnull NSString *)templateIdentifier preview:(nonnull PKShareablePassMetadataPreview *)preview API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos);
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(nonnull NSString *)credentialIdentifier sharingInstanceIdentifier:(nonnull NSString *)sharingInstanceIdentifier cardConfigurationIdentifier:(nonnull NSString *)templateIdentifier preview:(nonnull PKShareablePassMetadataPreview *)preview API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos);
@property (readonly, nonatomic, strong) NSString * _Nonnull credentialIdentifier;
@property (readonly, nonatomic, strong) NSString * _Nonnull sharingInstanceIdentifier;
@property (readonly, nonatomic, strong) NSString *templateIdentifier API_DEPRECATED("No longer supported.", ios(15.0, 16.0));
@property (readonly, nonatomic, strong) NSString *cardTemplateIdentifier API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, strong) NSString * _Nonnull cardConfigurationIdentifier;
@property (assign, nonatomic) BOOL requiresUnifiedAccessCapableDevice API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, strong) NSString *serverEnvironmentIdentifier API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, strong) PKShareablePassMetadataPreview *preview API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) CGImageRef passThumbnailImage API_DEPRECATED("No longer supported.", ios(14.0, 16.0), watchos(8.0, 9.0));
@property (readonly, nonatomic, strong) NSString * _Nonnull localizedDescription API_DEPRECATED("No longer supported.", ios(14.0, 16.0), watchos(8.0, 9.0));
@property (readonly, nonatomic, strong) NSString * _Nonnull ownerDisplayName API_DEPRECATED("No longer supported.", ios(14.0, 16.0), watchos(8.0, 9.0));
@property (nonatomic, strong) NSString *accountHash API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, strong) NSString *relyingPartyIdentifier API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
@end

enum __attribute__((enum_extensibility(open))) PKAddShareablePassConfigurationPrimaryAction : NSUInteger;
typedef enum PKAddShareablePassConfigurationPrimaryAction PKAddShareablePassConfigurationPrimaryAction;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos) PKAddShareablePassConfigurationPrimaryAction : NSUInteger {
    PKAddShareablePassConfigurationPrimaryActionAdd,
    PKAddShareablePassConfigurationPrimaryActionShare
};

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKAddShareablePassConfiguration : PKAddSecureElementPassConfiguration
+ (void)configurationForPassMetadata:(nonnull NSArray<PKShareablePassMetadata *> *)passMetadata provisioningPolicyIdentifier:(nonnull NSString *)provisioningPolicyIdentifier primaryAction:(PKAddShareablePassConfigurationPrimaryAction)action completion:(nonnull void (^)(PKAddShareablePassConfiguration * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("forPassMetaData(_:provisioningPolicyIdentifier:action:completion:)"))) API_DEPRECATED("No longer supported.", ios(14.0, 16.0), watchos(7.0, 9.0));
+ (void)configurationForPassMetadata:(nonnull NSArray<PKShareablePassMetadata *> *)passMetadata primaryAction:(PKAddShareablePassConfigurationPrimaryAction)action completion:(nonnull void (^)(PKAddShareablePassConfiguration * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("forPassMetadata(_:action:completion:)"))) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos, tvos);
@property (readonly, nonatomic) PKAddShareablePassConfigurationPrimaryAction primaryAction;
@property (readonly, nonatomic, strong) NSArray<PKShareablePassMetadata *> * _Nonnull credentialsMetadata;
@property (readonly, nonatomic, strong) NSString * _Nonnull provisioningPolicyIdentifier API_DEPRECATED("No longer supported.", ios(14.0, 16.0), watchos(7.0, 9.0));
@end

#ifdef __cplusplus
}
#endif
