#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <PassKit/PKPass.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKPassLibraryAddPassesStatus : NSInteger;
typedef enum PKPassLibraryAddPassesStatus PKPassLibraryAddPassesStatus;

enum API_AVAILABLE(macos(10.13), ios(7.0), watchos(3.0)) PKPassLibraryAddPassesStatus : NSInteger {
    PKPassLibraryDidAddPasses,
    PKPassLibraryShouldReviewPasses,
    PKPassLibraryDidCancelAddPasses
};
enum __attribute__((enum_extensibility(open))) PKAutomaticPassPresentationSuppressionResult : NSUInteger;
typedef enum PKAutomaticPassPresentationSuppressionResult PKAutomaticPassPresentationSuppressionResult;

enum API_AVAILABLE(macos(10.13), ios(9.0), watchos(10.2)) PKAutomaticPassPresentationSuppressionResult : NSUInteger {
    PKAutomaticPassPresentationSuppressionResultNotSupported = 0,
    PKAutomaticPassPresentationSuppressionResultAlreadyPresenting,
    PKAutomaticPassPresentationSuppressionResultDenied,
    PKAutomaticPassPresentationSuppressionResultCancelled,
    PKAutomaticPassPresentationSuppressionResultSuccess
};
enum __attribute__((enum_extensibility(open))) PKPassLibraryCapability : NSInteger;
typedef enum PKPassLibraryCapability PKPassLibraryCapability;

enum __attribute__((swift_name("PKPassLibrary.Capability"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0)) PKPassLibraryCapability : NSInteger {
    PKPassLibraryCapabilityBackgroundAddPasses
};
enum __attribute__((enum_extensibility(open))) PKPassLibraryAuthorizationStatus : NSInteger;
typedef enum PKPassLibraryAuthorizationStatus PKPassLibraryAuthorizationStatus;

enum __attribute__((swift_name("PKPassLibrary.AuthorizationStatus"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0)) PKPassLibraryAuthorizationStatus : NSInteger {
    PKPassLibraryAuthorizationStatusNotDetermined = -1,
    PKPassLibraryAuthorizationStatusDenied = 0,
    PKPassLibraryAuthorizationStatusAuthorized = 1,
    PKPassLibraryAuthorizationStatusRestricted = 2
};
typedef NSUInteger PKSuppressionRequestToken;

API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0))
@interface PKPassLibrary : NSObject
+ (BOOL)isPassLibraryAvailable API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
+ (PKSuppressionRequestToken)requestAutomaticPassPresentationSuppressionWithResponseHandler:(nonnull void (^)(PKAutomaticPassPresentationSuppressionResult))responseHandler API_AVAILABLE(ios(9.0), watchos(10.2));
+ (void)endAutomaticPassPresentationSuppressionWithRequestToken:(PKSuppressionRequestToken)requestToken API_AVAILABLE(ios(9.0), watchos(10.2));
+ (BOOL)isSuppressingAutomaticPassPresentation API_AVAILABLE(ios(9.0), watchos(10.2));
+ (BOOL)isPaymentPassActivationAvailable API_DEPRECATED("No longer supported.", ios(8.0, 9.0));
- (BOOL)isPaymentPassActivationAvailable API_DEPRECATED("No longer supported.", ios(9.0, 100000));
@property (readonly, getter=isSecureElementPassActivationAvailable, assign, nonatomic) BOOL secureElementPassActivationAvailable API_AVAILABLE(ios(13.4));
- (nonnull NSArray<PKPass *> *)passes;
- (nullable PKPass *)passWithPassTypeIdentifier:(nonnull NSString *)identifier serialNumber:(nonnull NSString *)serialNumber;
- (nonnull NSSet<PKSecureElementPass *> *)passesWithReaderIdentifier:(nonnull NSString *)readerIdentifier;
- (nonnull NSArray<PKPass *> *)passesOfType:(PKPassType)passType API_AVAILABLE(macos(10.12), ios(8.0), watchos(3.0));
- (nonnull NSArray<PKPaymentPass *> *)remotePaymentPasses API_DEPRECATED("No longer supported.", ios(9.0, 100000));
@property (readonly, copy, nonatomic) NSArray<PKSecureElementPass *> *remoteSecureElementPasses API_AVAILABLE(ios(13.4));
- (void)removePass:(nonnull PKPass *)pass;
- (BOOL)containsPass:(nonnull PKPass *)pass;
- (BOOL)replacePassWithPass:(nonnull PKPass *)pass;
- (void)addPasses:(nonnull NSArray<PKPass *> *)passes withCompletionHandler:(nullable void (^)(PKPassLibraryAddPassesStatus))completion API_AVAILABLE(macos(10.12), ios(7.0), watchos(3.0));
- (void)addPassesWithData:(nonnull NSArray<NSData *> *)passesData completionHandler:(nonnull void (^)(PKPassLibraryAddPassesStatus))completionHandler __attribute__((swift_name("addPasses(data:completion:)"))) API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(macos, watchos);
- (void)addPassesFromArchiveAtFileURL:(nonnull NSURL *)passesArchiveFileURL completionHandler:(nonnull void (^)(PKPassLibraryAddPassesStatus))completionHandler __attribute__((swift_name("addPasses(fromArchiveAt:completion:)"))) API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(macos, watchos);
- (void)addPassesFromArchiveWithData:(nonnull NSData *)passesArchiveData completionHandler:(nonnull void (^)(PKPassLibraryAddPassesStatus))completionHandler __attribute__((swift_name("addPasses(fromArchiveData:completion:)"))) API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(macos, watchos);
- (void)openPaymentSetup API_AVAILABLE(macos(10.12), ios(8.3)) API_UNAVAILABLE(watchos);
- (void)openPaymentSetupWithMerchantIdentifier:(nonnull NSString *)merchantIdentifier __attribute__((swift_name("openPaymentSetup(merchantIdentifier:)"))) __attribute__((swift_name("openPaymentSetup(merchantIdentifier:)"))) API_AVAILABLE(macos(26.4), ios(26.4), visionos(26.4)) API_UNAVAILABLE(watchos);
- (void)presentPaymentPass:(nonnull PKPaymentPass *)pass API_DEPRECATED("No longer supported.", ios(10.0, 100000)) API_UNAVAILABLE(watchos);
- (void)presentSecureElementPass:(nonnull PKSecureElementPass *)pass API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos);
- (BOOL)canAddPaymentPassWithPrimaryAccountIdentifier:(nonnull NSString *)primaryAccountIdentifier API_DEPRECATED("No longer supported.", ios(9.0, 100000));
- (BOOL)canAddSecureElementPassWithPrimaryAccountIdentifier:(nonnull NSString *)primaryAccountIdentifier __attribute__((swift_name("canAddSecureElementPass(primaryAccountIdentifier:)"))) API_AVAILABLE(ios(13.4));
- (BOOL)canAddFelicaPass API_AVAILABLE(ios(10.1), watchos(3.1));
- (void)activatePaymentPass:(nonnull PKPaymentPass *)paymentPass withActivationData:(nonnull NSData *)activationData completion:(nullable void (^)(BOOL, NSError * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(8.0, 100000)) __attribute__((swift_async(none)));
- (void)activatePaymentPass:(nonnull PKPaymentPass *)paymentPass withActivationCode:(nonnull NSString *)activationCode completion:(nullable void (^)(BOOL, NSError * _Nonnull))completion API_DEPRECATED("No longer supported.", ios(8.0, 9.0)) API_UNAVAILABLE(watchos) __attribute__((swift_async(none)));
- (void)activateSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass withActivationData:(nonnull NSData *)activationData completion:(nullable void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_name("activate(_:activationData:completion:)"))) API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(watchos);
- (void)signData:(nonnull NSData *)signData withSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass completion:(nonnull void (^)(NSData * _Nullable __strong, NSData * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("sign(_:using:completion:)"))) API_DEPRECATED("No longer supported.", ios(13.4, 26.0), watchos(6.2, 26.0));
- (void)encryptedServiceProviderDataForSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass completion:(nonnull void (^)(NSDictionary * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("encryptedServiceProviderData(for:completion:)"))) API_AVAILABLE(ios(16.0), watchos(9.0));
- (void)serviceProviderDataForSecureElementPass:(nonnull PKSecureElementPass *)secureElementPass completion:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("serviceProviderData(for:completion:)"))) API_AVAILABLE(ios(15.0), watchos(8.0));
- (PKPassLibraryAuthorizationStatus)authorizationStatusForCapability:(PKPassLibraryCapability)capability API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0));
- (void)requestAuthorizationForCapability:(PKPassLibraryCapability)capability completion:(nonnull void (^)(PKPassLibraryAuthorizationStatus))completion API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0));
@end

typedef NSString *PKPassLibraryNotificationName __attribute__((swift_wrapper(struct)));
extern const PKPassLibraryNotificationName _Nonnull PKPassLibraryDidChangeNotification API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
extern const PKPassLibraryNotificationName _Nonnull PKPassLibraryRemotePaymentPassesDidChangeNotification API_AVAILABLE(macos(10.12), ios(9.0), watchos(3.0));
typedef NSString *PKPassLibraryNotificationKey __attribute__((swift_wrapper(enum)));
extern const PKPassLibraryNotificationKey _Nonnull PKPassLibraryAddedPassesUserInfoKey API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
extern const PKPassLibraryNotificationKey _Nonnull PKPassLibraryReplacementPassesUserInfoKey API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
extern const PKPassLibraryNotificationKey _Nonnull PKPassLibraryRemovedPassInfosUserInfoKey API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
extern const PKPassLibraryNotificationKey _Nonnull PKPassLibraryPassTypeIdentifierUserInfoKey API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
extern const PKPassLibraryNotificationKey _Nonnull PKPassLibrarySerialNumberUserInfoKey API_AVAILABLE(macos(10.12), ios(6.0), watchos(3.0));
extern const PKPassLibraryNotificationKey _Nonnull PKPassLibraryRecoveredPassesUserInfoKey API_AVAILABLE(ios(15.0), watchos(8.0));

#ifdef __cplusplus
}
#endif
