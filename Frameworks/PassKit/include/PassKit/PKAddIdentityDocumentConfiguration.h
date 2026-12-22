#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKAddSecureElementPassConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKAddIdentityDocumentType : NSInteger;
typedef enum PKAddIdentityDocumentType PKAddIdentityDocumentType;

enum PKAddIdentityDocumentType : NSInteger {
    PKAddIdentityDocumentTypeIDCard __attribute__((swift_name("idCard"))),
    PKAddIdentityDocumentTypeMDL __attribute__((swift_name("mDL"))),
    PKAddIdentityDocumentTypePhotoID
};

API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKIdentityDocumentMetadata : NSObject
- (null_unspecified instancetype)init __attribute__((unavailable));
+ (null_unspecified instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong, nonnull) NSString *credentialIdentifier;
@property (readonly, nonatomic, strong, nonnull) NSString *sharingInstanceIdentifier;
@property (readonly, nonatomic, strong, nonnull) NSString *cardTemplateIdentifier;
@property (readonly, nonatomic, strong, nonnull) NSString *cardConfigurationIdentifier;
@property (nonatomic, strong, nonnull) NSString *serverEnvironmentIdentifier;
@property (readonly, nonatomic, strong, nonnull) NSString *issuingCountryCode API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) PKAddIdentityDocumentType documentType API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKAddIdentityDocumentMetadata : PKIdentityDocumentMetadata
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(NSString * _Nonnull)credentialIdentifier sharingInstanceIdentifier:(NSString * _Nonnull)sharingInstanceIdentifier cardTemplateIdentifier:(NSString * _Nonnull)templateIdentifier issuingCountryCode:(NSString * _Nonnull)issuingCountryCode documentType:(PKAddIdentityDocumentType)documentType preview:(PKAddPassMetadataPreview * _Nonnull)preview;
@property (readonly, nonatomic, strong, nonnull) PKAddPassMetadataPreview *preview;
@end

API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKJapanIndividualNumberCardMetadata : PKIdentityDocumentMetadata
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(NSString * _Nonnull)credentialIdentifier sharingInstanceIdentifier:(NSString * _Nonnull)sharingInstanceIdentifier cardTemplateIdentifier:(NSString * _Nonnull)templateIdentifier preview:(PKAddPassMetadataPreview * _Nonnull)preview;
- (nonnull instancetype)initWithProvisioningCredentialIdentifier:(NSString * _Nonnull)credentialIdentifier sharingInstanceIdentifier:(NSString * _Nonnull)sharingInstanceIdentifier cardConfigurationIdentifier:(NSString * _Nonnull)cardConfigurationIdentifier preview:(PKAddPassMetadataPreview * _Nonnull)preview;
@property (copy, nonatomic, nullable) NSString *authenticationPassword;
@property (copy, nonatomic, nullable) NSString *signingPassword;
@property (readwrite, nonatomic, strong, nonnull) PKAddPassMetadataPreview *preview;
@end

API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(watchos, tvos)
@interface PKAddIdentityDocumentConfiguration : PKAddSecureElementPassConfiguration
+ (void)configurationForMetadata:(PKIdentityDocumentMetadata * _Nonnull)metadata completion:(void (^ _Nonnull)(PKAddIdentityDocumentConfiguration * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("forMetadata(_:completion:)")));
@property (readonly, nonatomic, strong, nonnull) PKIdentityDocumentMetadata *metadata;
@end

#ifdef __cplusplus
}
#endif
