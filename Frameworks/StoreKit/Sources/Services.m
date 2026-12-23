#import "Bridge.h"

// The store's other services and views, none of which are here.

static void Answer(dispatch_block_t body) { dispatch_async(dispatch_get_main_queue(), body); }

@implementation SKCloudServiceController
+ (SKCloudServiceAuthorizationStatus)authorizationStatus { return SKCloudServiceAuthorizationStatusRestricted; }
+ (void)requestAuthorization:(void (^)(SKCloudServiceAuthorizationStatus))completionHandler { Answer(^{ completionHandler(self.authorizationStatus); }); }

static void Refuse(void (^handler)(NSString *, NSError *)) { Answer(^{ handler(nil, SKStoreError(SKErrorCloudServicePermissionDenied)); }); }
- (void)requestCapabilitiesWithCompletionHandler:(void (^)(SKCloudServiceCapability, NSError *))completionHandler {
    Answer(^{ completionHandler(SKCloudServiceCapabilityNone, SKStoreError(SKErrorCloudServicePermissionDenied)); });
}
- (void)requestStorefrontCountryCodeWithCompletionHandler:(void (^)(NSString *, NSError *))completionHandler { Refuse(completionHandler); }
- (void)requestStorefrontIdentifierWithCompletionHandler:(void (^)(NSString *, NSError *))completionHandler { Refuse(completionHandler); }
- (void)requestUserTokenForDeveloperToken:(NSString *)developerToken completionHandler:(void (^)(NSString *, NSError *))completionHandler { Refuse(completionHandler); }
#if !TARGET_OS_OSX
- (void)requestPersonalizationTokenForClientToken:(NSString *)clientToken withCompletionHandler:(void (^)(NSString *, NSError *))completionHandler { Refuse(completionHandler); }
#endif
@end

@implementation SKArcadeService
+ (void)registerArcadeAppWithRandomFromLib:(NSData *)randomFromLib randomFromLibLength:(uint32_t)randomFromLibLength
                             resultHandler:(void (^)(NSData *, uint32_t, NSData *, uint32_t, NSError *))resultHandler {
    Answer(^{ resultHandler(nil, 0, nil, 0, SKStoreError(SKErrorUnsupportedPlatform)); });
}
+ (void)arcadeSubscriptionStatusWithNonce:(uint64_t)nonce resultHandler:(void (^)(NSData *, uint32_t, NSData *, uint32_t, NSError *))resultHandler {
    Answer(^{ resultHandler(nil, 0, nil, 0, SKStoreError(SKErrorUnsupportedPlatform)); });
}
+ (void)repairArcadeApp {}
@end

/// Nothing is shown, as when the system decides not to ask.
@implementation SKStoreReviewController
+ (void)requestReview {}
#if TARGET_OS_IOS
+ (void)requestReviewInScene:(UIWindowScene *)windowScene {}
#endif
@end

@implementation SKStoreProductViewController
- (void)loadProductWithParameters:(NSDictionary<NSString *, id> *)parameters completionBlock:(void (^)(BOOL, NSError *))block {
    if (block) Answer(^{ block(NO, SKStoreError(SKErrorStoreProductNotAvailable)); });
}
#if !TARGET_OS_OSX
- (void)loadProductWithParameters:(NSDictionary<NSString *, id> *)parameters impression:(SKAdImpression *)impression completionBlock:(void (^)(BOOL, NSError *))block {
    [self loadProductWithParameters:parameters completionBlock:block];
}
#endif
@end

#if !TARGET_OS_OSX
@implementation SKCloudServiceSetupViewController
- (void)loadWithOptions:(NSDictionary<SKCloudServiceSetupOptionsKey, id> *)options completionHandler:(void (^)(BOOL, NSError *))completionHandler {
    if (completionHandler) Answer(^{ completionHandler(NO, SKStoreError(SKErrorCloudServicePermissionDenied)); });
}
@end
#endif
