#pragma once
#include <os/availability.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderItem.h>
#import <FileProvider/NSFileProviderEnumerating.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderSearchResult
@property (readonly, copy, nonatomic) NSFileProviderItemIdentifier _Nonnull itemIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull filename;
@property (readonly, copy, nonatomic, nullable) NSDate *creationDate;
@property (readonly, copy, nonatomic, nullable) NSDate *contentModificationDate;
@property (readonly, copy, nonatomic, nullable) NSDate *lastUsedDate;
@property (readonly, copy, nonatomic) UTType * _Nonnull contentType;
@property (readonly, copy, nonatomic, nullable) NSNumber *documentSize;
@end

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderSearchEnumerationObserver <NSObject>
- (void)didEnumerateSearchResults:(nonnull NSArray<id<NSFileProviderSearchResult>> *)searchResults;
- (void)finishEnumeratingUpToPage:(nullable NSFileProviderPage)nextPage __attribute__((swift_name("finishEnumerating(upTo:)")));
- (void)finishEnumeratingWithError:(nonnull NSError *)error;
@property (readonly, nonatomic) NSInteger maximumNumberOfResultsPerPage;
@end

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderSearchEnumerator <NSObject>
- (void)invalidate;
- (void)enumerateSearchResultsForObserver:(nonnull id<NSFileProviderSearchEnumerationObserver>)observer startingAtPage:(NSFileProviderPage _Nullable)page __attribute__((swift_name("enumerateSearchResults(for:startingAt:)")));
@end

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(watchos, tvos, ios, macCatalyst)
@interface NSFileProviderStringSearchRequest : NSObject
@property (readonly, nonatomic) NSString * _Nonnull query;
@property (readonly, nonatomic) NSInteger desiredNumberOfResults;
@end

API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol NSFileProviderSearching <NSObject>
- (nonnull id<NSFileProviderSearchEnumerator>)searchEnumeratorForStringSearchRequest:(nonnull NSFileProviderStringSearchRequest *)request;
@end

#ifdef __cplusplus
}
#endif
