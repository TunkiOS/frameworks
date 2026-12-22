#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderItem.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain _Nonnull NSFileProviderErrorDomain API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
extern const NSErrorUserInfoKey NSFileProviderErrorCollidingItemKey API_DEPRECATED("No longer supported.", ios(8.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos, macCatalyst);
extern const NSErrorUserInfoKey NSFileProviderErrorItemKey API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
extern const NSErrorUserInfoKey _Nonnull NSFileProviderErrorNonExistentItemIdentifierKey API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
enum NSFileProviderErrorCode : NSInteger;
typedef enum NSFileProviderErrorCode NSFileProviderErrorCode;

enum __attribute__((ns_error_domain(NSFileProviderErrorDomain))) API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos) NSFileProviderErrorCode : NSInteger {
    NSFileProviderErrorNotAuthenticated = -1000,
    NSFileProviderErrorFilenameCollision = -1001,
    NSFileProviderErrorSyncAnchorExpired = -1002,
    NSFileProviderErrorPageExpired = NSFileProviderErrorSyncAnchorExpired,
    NSFileProviderErrorInsufficientQuota = -1003,
    NSFileProviderErrorServerUnreachable = -1004,
    NSFileProviderErrorNoSuchItem = -1005,
    NSFileProviderErrorDeletionRejected API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -1006,
    NSFileProviderErrorDirectoryNotEmpty API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -1007,
    NSFileProviderErrorProviderNotFound API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2001,
    NSFileProviderErrorProviderTranslocated API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = -2002,
    NSFileProviderErrorOlderExtensionVersionRunning API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = -2003,
    NSFileProviderErrorNewerExtensionVersionFound API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = -2004,
    NSFileProviderErrorCannotSynchronize API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2005,
    NSFileProviderErrorNonEvictableChildren API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2006,
    NSFileProviderErrorUnsyncedEdits API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2007,
    NSFileProviderErrorNonEvictable API_AVAILABLE(macos(11.3), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2008,
    NSFileProviderErrorVersionNoLongerAvailable API_AVAILABLE(macos(12.3)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst) = -2009,
    NSFileProviderErrorExcludedFromSync API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2010,
    NSFileProviderErrorDomainDisabled API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2011,
    NSFileProviderErrorProviderDomainTemporarilyUnavailable API_AVAILABLE(macos(14.1), ios(17.1)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2012,
    NSFileProviderErrorProviderDomainNotFound API_AVAILABLE(macos(14.1), ios(17.1)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2013,
    NSFileProviderErrorApplicationExtensionNotFound API_AVAILABLE(macos(14.1), ios(17.1)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2014,
    NSFileProviderErrorLocalVersionConflictingWithServer API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) = -2015
};

@interface NSError(NSFileProviderError)
+ (nonnull instancetype)fileProviderErrorForCollisionWithItem:(nonnull NSFileProviderItem)existingItem API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
+ (nonnull instancetype)fileProviderErrorForNonExistentItemWithIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, watchos, tvos);
+ (nonnull instancetype)fileProviderErrorForRejectedDeletionOfItem:(nonnull NSFileProviderItem)updatedVersion __attribute__((swift_name("fileProviderErrorForRejectedDeletion(of:)"))) API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
