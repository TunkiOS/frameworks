#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Anything.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSGeneral)
/// The name to show.
@property (copy, nullable) NSString *displayName;
/// Other names.
@property (copy, nullable) NSArray<NSString *> *alternateNames;
/// Where the file is.
@property (copy, nullable) NSString *path;
/// The URL of the file or page.
@property (strong, nullable) NSURL *contentURL;
/// A file with a small image.
@property (strong, nullable) NSURL *thumbnailURL;
/// A small image.
@property (copy, nullable) NSData *thumbnailData;
/// A file with a small image for a dark background.
@property (strong, nullable) NSURL *darkThumbnailURL API_AVAILABLE(ios(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The item that this one belongs to, without which it isn't kept.
@property (copy, nullable) NSString *relatedUniqueIdentifier;
/// The item that this one belongs to, without which it is kept all the same.
@property (copy, nullable) NSString *weakRelatedUniqueIdentifier API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// When an attribute was last changed.
@property (strong, nullable) NSDate *metadataModificationDate;
/// The type of the item.
@property (copy, nullable) NSString *contentType;
/// The type of the item, and all types that it conforms to.
@property (copy, nullable) NSArray<NSString *> *contentTypeTree;
/// Words to find it by.
@property (copy, nullable) NSArray<NSString *> *keywords;
/// The title.
@property (copy, nullable) NSString *title;
/// The version.
@property (copy, nullable) NSString *version;
/// Whether the user made it.
@property (getter=isUserCreated, strong, nullable) NSNumber *userCreated API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the user bought it or owns it in another way.
@property (getter=isUserOwned, strong, nullable) NSNumber *userOwned API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the user chose it or put it in order.
@property (getter=isUserCurated, strong, nullable) NSNumber *userCurated API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// How important it is among the program's items, from 0 to 100.
@property (strong, nullable) NSNumber *rankingHint API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// What group it belongs to.
@property (copy, nullable) NSString *domainIdentifier API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// A summary of the text, which the system wrote.
@property (readonly, copy, nonatomic, nullable) NSString *textContentSummary API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
/// The text that was heard or seen in it.
@property (nonatomic, strong, nullable) NSString *transcribedTextContent API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

/// What can be done with a result.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSActionExtras)
/// Whether the first phone number can be called.
@property (strong, nullable) NSNumber *supportsPhoneCall;
/// Whether there is a way to the latitude and longitude.
@property (strong, nullable) NSNumber *supportsNavigation;
/// The buttons to show, which the program has listed.
@property (copy) NSArray<NSString *> * _Nonnull actionIdentifiers API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The type in which it can be shared.
@property (copy, nullable) UTType *sharedItemContentType API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

/// What the item is in.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSContainment)
/// The title of what it is in.
@property (copy, nullable) NSString *containerTitle;
/// The name to show of what it is in.
@property (copy, nullable) NSString *containerDisplayName;
/// What tells that from others.
@property (copy, nullable) NSString *containerIdentifier;
/// Where in it the item is.
@property (strong, nullable) NSNumber *containerOrder;
@end

/// What the program can give of the item.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSItemProvider)
/// The types it has as data.
@property (copy, nullable) NSArray<NSString *> *providerDataTypeIdentifiers API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The types it has as a copied file.
@property (copy, nullable) NSArray<NSString *> *providerFileTypeIdentifiers API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The types it has as a file that can be used where it is.
@property (copy, nullable) NSArray<NSString *> *providerInPlaceFileTypeIdentifiers API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
