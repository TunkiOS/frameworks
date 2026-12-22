#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderDomain.h>
#import <FileProvider/NSFileProviderManager.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) __attribute__((swift_name("NSFileProviderKnownFolderLocations.Location")))
@interface NSFileProviderKnownFolderLocation : NSObject
- (nonnull instancetype)initWithParentItemIdentifier:(nonnull NSFileProviderItemIdentifier)parentItemIdentifier filename:(nonnull NSString *)filename;
- (nonnull instancetype)initWithExistingItemIdentifier:(nonnull NSFileProviderItemIdentifier)existingItemIdentifier;
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst)
@interface NSFileProviderKnownFolderLocations : NSObject
@property (assign, readwrite, nonatomic) BOOL shouldCreateBinaryCompatibilitySymlink;
@property (readwrite, nonatomic, strong, nullable) NSFileProviderKnownFolderLocation *desktopLocation;
@property (readwrite, nonatomic, strong, nullable) NSFileProviderKnownFolderLocation *documentsLocation;
- (nonnull instancetype)init;
@end

@interface NSFileProviderManager(KnownFolders)
- (void)claimKnownFolders:(nonnull NSFileProviderKnownFolderLocations *)knownFolders localizedReason:(nonnull NSString *)localizedReason completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("claimKnownFolders(_:localizedReason:completionHandler:)"))) API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
- (void)releaseKnownFolders:(NSFileProviderKnownFolders)knownFolders localizedReason:(nonnull NSString *)localizedReason completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("releaseKnownFolders(_:localizedReason:completionHandler:)"))) API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst);
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderKnownFolderSupporting <NSObject>
- (void)getKnownFolderLocations:(NSFileProviderKnownFolders)knownFolders completionHandler:(nonnull void (^)(NSFileProviderKnownFolderLocations * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

#ifdef __cplusplus
}
#endif
