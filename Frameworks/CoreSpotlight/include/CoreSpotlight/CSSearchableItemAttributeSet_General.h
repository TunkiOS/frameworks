#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSGeneral)
@property (copy, nullable) NSString *displayName;
@property (copy, nullable) NSArray<NSString *> *alternateNames;
@property (copy, nullable) NSString *path;
@property (strong, nullable) NSURL *contentURL;
@property (strong, nullable) NSURL *thumbnailURL;
@property (copy, nullable) NSData *thumbnailData;
@property (strong, nullable) NSURL *darkThumbnailURL API_AVAILABLE(ios(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *relatedUniqueIdentifier;
@property (copy, nullable) NSString *weakRelatedUniqueIdentifier API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NSDate *metadataModificationDate;
@property (copy, nullable) NSString *contentType;
@property (copy, nullable) NSArray<NSString *> *contentTypeTree;
@property (copy, nullable) NSArray<NSString *> *keywords;
@property (copy, nullable) NSString *title;
@property (copy, nullable) NSString *version;
@property (getter=isUserCreated, strong, nullable) NSNumber *userCreated API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (getter=isUserOwned, strong, nullable) NSNumber *userOwned API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (getter=isUserCurated, strong, nullable) NSNumber *userCurated API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (strong, nullable) NSNumber *rankingHint API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSString *domainIdentifier API_AVAILABLE(ios(10.0), macos(10.12), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonatomic, nullable) NSString *textContentSummary API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, strong, nullable) NSString *transcribedTextContent API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSActionExtras)
@property (strong, nullable) NSNumber *supportsPhoneCall;
@property (strong, nullable) NSNumber *supportsNavigation;
@property (copy) NSArray<NSString *> * _Nonnull actionIdentifiers API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy, nullable) UTType *sharedItemContentType API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSContainment)
@property (copy, nullable) NSString *containerTitle;
@property (copy, nullable) NSString *containerDisplayName;
@property (copy, nullable) NSString *containerIdentifier;
@property (strong, nullable) NSNumber *containerOrder;
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSItemProvider)
@property (copy, nullable) NSArray<NSString *> *providerDataTypeIdentifiers API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSArray<NSString *> *providerFileTypeIdentifiers API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSArray<NSString *> *providerInPlaceFileTypeIdentifiers API_AVAILABLE(ios(11.0), macos(10.13), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
