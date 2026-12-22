#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/NSMenu.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface FIFinderSyncController : NSExtensionContext
+ (nonnull instancetype)defaultController API_UNAVAILABLE(ios);
@property (copy, null_resettable) NSSet<NSURL *> *directoryURLs;
- (void)setBadgeImage:(nonnull NSImage *)image label:(nullable NSString *)label forBadgeIdentifier:(nonnull NSString *)badgeID API_UNAVAILABLE(ios);
- (void)setBadgeIdentifier:(nonnull NSString *)badgeID forURL:(nonnull NSURL *)url API_UNAVAILABLE(ios);
- (nullable NSURL *)targetedURL API_UNAVAILABLE(ios);
- (nullable NSArray<NSURL *> *)selectedItemURLs API_UNAVAILABLE(ios);
- (nullable NSDate *)lastUsedDateForItemWithURL:(nonnull NSURL *)itemURL API_UNAVAILABLE(ios);
- (void)setLastUsedDate:(nonnull NSDate *)lastUsedDate forItemWithURL:(nonnull NSURL *)itemURL completion:(nonnull void (^)(NSError * _Nonnull))completion API_UNAVAILABLE(ios);
- (nullable NSData *)tagDataForItemWithURL:(nonnull NSURL *)itemURL API_UNAVAILABLE(ios);
- (void)setTagData:(nullable NSData *)tagData forItemWithURL:(nonnull NSURL *)itemURL completion:(nonnull void (^)(NSError * _Nonnull))completion API_UNAVAILABLE(ios);
@property (readonly, getter=isExtensionEnabled, class) BOOL extensionEnabled API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios);
+ (void)showExtensionManagementInterface API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios);
@end

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) FIMenuKind : NSUInteger;
typedef enum FIMenuKind FIMenuKind API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) FIMenuKind : NSUInteger {
    FIMenuKindContextualMenuForItems API_UNAVAILABLE(ios) = 0,
    FIMenuKindContextualMenuForContainer API_UNAVAILABLE(ios) = 1,
    FIMenuKindContextualMenuForSidebar API_UNAVAILABLE(ios) = 2,
    FIMenuKindToolbarItemMenu API_UNAVAILABLE(ios) = 3
};

API_UNAVAILABLE(ios)
@protocol FIFinderSync
@optional
- (nullable NSMenu *)menuForMenuKind:(FIMenuKind)menu API_UNAVAILABLE(ios);
- (void)beginObservingDirectoryAtURL:(nonnull NSURL *)url API_UNAVAILABLE(ios);
- (void)endObservingDirectoryAtURL:(nonnull NSURL *)url API_UNAVAILABLE(ios);
- (void)requestBadgeIdentifierForURL:(nonnull NSURL *)url API_UNAVAILABLE(ios);
@property (readonly, copy) NSString * _Nonnull toolbarItemName;
@property (readonly, copy) NSImage * _Nonnull toolbarItemImage;
@property (readonly, copy) NSString * _Nonnull toolbarItemToolTip;
- (nonnull NSArray<NSFileProviderServiceName> *)supportedServiceNamesForItemWithURL:(nonnull NSURL *)itemURL API_UNAVAILABLE(ios);
- (nullable NSXPCListenerEndpoint *)makeListenerEndpointForServiceName:(nonnull NSFileProviderServiceName)serviceName itemURL:(nonnull NSURL *)itemURL andReturnError:(NSError * _Nullable * _Nullable)error API_UNAVAILABLE(ios);
- (void)valuesForAttributes:(nonnull NSArray<NSURLResourceKey> *)attributes forItemWithURL:(nonnull NSURL *)itemURL completion:(nonnull void (^)(NSDictionary<NSURLResourceKey,id> * _Nonnull __strong, NSError * _Nullable))completion API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios)
@interface FIFinderSync : NSObject <FIFinderSync, NSExtensionRequestHandling>
@end

#ifdef __cplusplus
}
#endif
