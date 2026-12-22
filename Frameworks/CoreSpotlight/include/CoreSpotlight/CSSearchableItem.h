#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull CSSearchableItemActionType API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSSearchableItemActivityIdentifier API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSActionIdentifier API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
extern NSString *const _Nonnull CSQueryContinuationActionType API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSSearchQueryString API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CSSearchableItemUpdateListenerOptions : NSUInteger;
typedef enum CSSearchableItemUpdateListenerOptions CSSearchableItemUpdateListenerOptions;

enum __attribute__((swift_name("CSSearchableItem.UpdateListenerOptions"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos) CSSearchableItemUpdateListenerOptions : NSUInteger {
    CSSearchableItemUpdateListenerOptionDefault = 0,
    CSSearchableItemUpdateListenerOptionSummarization = 1 << 1,
    CSSearchableItemUpdateListenerOptionPriority = 1 << 2
};

API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItem : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithUniqueIdentifier:(nullable NSString *)uniqueIdentifier domainIdentifier:(nullable NSString *)domainIdentifier attributeSet:(nonnull CSSearchableItemAttributeSet *)attributeSet;
- (NSComparisonResult)compareByRank:(nonnull CSSearchableItem *)other API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy) NSString * _Nonnull uniqueIdentifier;
@property (copy, nullable) NSString *domainIdentifier;
@property (copy, null_resettable) NSDate *expirationDate;
@property (strong) CSSearchableItemAttributeSet * _Nonnull attributeSet;
@property (assign) BOOL isUpdate;
@property (assign) CSSearchableItemUpdateListenerOptions updateListenerOptions API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
