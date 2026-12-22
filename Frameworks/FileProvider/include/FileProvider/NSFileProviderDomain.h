#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderExtension.h>

typedef NSString *NSFileProviderDomainIdentifier API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst)
@interface NSFileProviderDomainVersion : NSObject <NSSecureCoding>
- (nonnull NSFileProviderDomainVersion *)next;
- (NSComparisonResult)compare:(nonnull NSFileProviderDomainVersion *)otherVersion __attribute__((swift_private));
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderDomainTestingModes : NSUInteger;
typedef enum NSFileProviderDomainTestingModes NSFileProviderDomainTestingModes API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

enum __attribute__((swift_name("NSFileProviderDomain.TestingModes"))) NSFileProviderDomainTestingModes : NSUInteger {
    NSFileProviderDomainTestingModeAlwaysEnabled = 1 << 0,
    NSFileProviderDomainTestingModeInteractive = 1 << 1
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFileProviderKnownFolders : NSUInteger;
typedef enum NSFileProviderKnownFolders NSFileProviderKnownFolders API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);

enum NSFileProviderKnownFolders : NSUInteger {
    NSFileProviderDesktop = 1 << 0,
    NSFileProviderDocuments = 1 << 1
};

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos)
@interface NSFileProviderDomain : NSObject
- (nonnull instancetype)initWithIdentifier:(nonnull NSFileProviderDomainIdentifier)identifier displayName:(nonnull NSString *)displayName pathRelativeToDocumentStorage:(nonnull NSString *)pathRelativeToDocumentStorage API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
- (nonnull instancetype)initWithIdentifier:(nonnull NSFileProviderDomainIdentifier)identifier displayName:(nonnull NSString *)displayName API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
- (nonnull instancetype)initWithDisplayName:(nonnull NSString *)displayName userInfo:(nonnull NSDictionary *)userInfo volumeURL:(nullable NSURL *)volumeURL API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@property (readonly, copy) NSFileProviderDomainIdentifier _Nonnull identifier;
@property (readonly, copy) NSString * _Nonnull displayName;
@property (readonly, copy) NSString * _Nonnull pathRelativeToDocumentStorage API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos);
@property (readonly, getter=isDisconnected) BOOL disconnected API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (readonly) BOOL userEnabled API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (getter=isHidden, assign, readwrite) BOOL hidden API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (readonly, getter=isReplicated) BOOL replicated API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (assign, readwrite) NSFileProviderDomainTestingModes testingModes API_AVAILABLE(ios(16.0), macos(11.3)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, nonatomic, nullable) NSData *backingStoreIdentity API_AVAILABLE(ios(16.0), macos(12.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (assign, readwrite) BOOL supportsSyncingTrash API_AVAILABLE(ios(18.0), macos(13.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@property (readonly, nonatomic, nullable) NSUUID *volumeUUID API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (readwrite, copy, nonatomic, nullable) NSDictionary *userInfo API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (readonly, assign) NSFileProviderKnownFolders replicatedKnownFolders API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (assign, readwrite) NSFileProviderKnownFolders supportedKnownFolders API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@property (assign, readwrite) BOOL supportsStringSearchRequest API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@end

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos)
@interface NSFileProviderExtension(NSFileProviderDomain)
@property (readonly, nonatomic, nullable) NSFileProviderDomain *domain;
@end

extern const NSNotificationName _Nonnull NSFileProviderDomainDidChange API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
typedef NSString *NSFileProviderUserInfoKey API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) __attribute__((swift_wrapper(struct)));
extern const NSFileProviderUserInfoKey NSFileProviderUserInfoExperimentIDKey __attribute__((swift_name("NSFileProviderUserInfoKey.experimentID"))) API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);

#ifdef __cplusplus
}
#endif
