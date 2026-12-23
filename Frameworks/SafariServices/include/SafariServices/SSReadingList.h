#pragma once
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The web pages that the user wants to read later.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macCatalyst(14.0))
@interface SSReadingList : NSObject

/// The user's list, or nil if there is none, as here.
+ (nullable SSReadingList *)defaultReadingList;
- (instancetype)init NS_UNAVAILABLE;
/// Whether a page can be in the list, which is one with an `http` or `https` address.
+ (BOOL)supportsURL:(NSURL *)URL;
/// Adds a page.
- (BOOL)addReadingListItemWithURL:(NSURL *)URL title:(nullable NSString *)title previewText:(nullable NSString *)previewText error:(NSError **)error;

@end

/// The domain of the errors of `SSReadingList`.
__attribute__((visibility("default"))) extern NSString *const SSReadingListErrorDomain API_AVAILABLE(ios(7.0), macCatalyst(14.0));

/// Why a page couldn't be added.
typedef NS_ENUM(NSInteger, SSReadingListErrorCode) {
    /// The address is neither `http` nor `https`.
    SSReadingListErrorURLSchemeNotAllowed = 1,
} API_AVAILABLE(ios(7.0), macCatalyst(14.0));

NS_ASSUME_NONNULL_END
