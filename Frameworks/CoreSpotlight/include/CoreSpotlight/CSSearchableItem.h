#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The activity of a user who opened an item that was found.
extern NSString *const _Nonnull CSSearchableItemActionType API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The item's identifier in such an activity.
extern NSString *const _Nonnull CSSearchableItemActivityIdentifier API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The button's identifier in such an activity, if one was used.
extern NSString *const _Nonnull CSActionIdentifier API_AVAILABLE(ios(15.0), visionos(1.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// The activity of a user who wants to go on searching in the program.
extern NSString *const _Nonnull CSQueryContinuationActionType API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// What the user searched for, in such an activity.
extern NSString *const _Nonnull CSSearchQueryString API_AVAILABLE(macos(10.12), ios(10.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CSSearchableItemUpdateListenerOptions : NSUInteger;
typedef enum CSSearchableItemUpdateListenerOptions CSSearchableItemUpdateListenerOptions;

/// What a program wants to be told of an item.
enum __attribute__((swift_name("CSSearchableItem.UpdateListenerOptions"))) API_AVAILABLE(macos(15.4), ios(18.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos) CSSearchableItemUpdateListenerOptions : NSUInteger {
    /// Nothing.
    CSSearchableItemUpdateListenerOptionDefault = 0,
    /// Its summary.
    CSSearchableItemUpdateListenerOptionSummarization = 1 << 1,
    /// Whether it is important.
    CSSearchableItemUpdateListenerOptionPriority = 1 << 2
};

/// Something of the program's that can be found.
API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItem : NSObject <NSSecureCoding, NSCopying>
/// Makes an item. Without an identifier it gets a new one.
- (nonnull instancetype)initWithUniqueIdentifier:(nullable NSString *)uniqueIdentifier domainIdentifier:(nullable NSString *)domainIdentifier attributeSet:(nonnull CSSearchableItemAttributeSet *)attributeSet;
/// Which of two found items fits the search better.
- (NSComparisonResult)compareByRank:(nonnull CSSearchableItem *)other API_AVAILABLE(macos(13.0), ios(16.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// What tells the item from others.
@property (copy) NSString * _Nonnull uniqueIdentifier;
/// What group the item belongs to. Dots divide groups in groups.
@property (copy, nullable) NSString *domainIdentifier;
/// When the item leaves the index. That is after a month unless this is set.
@property (copy, null_resettable) NSDate *expirationDate;
/// What there is to know about the item.
@property (strong) CSSearchableItemAttributeSet * _Nonnull attributeSet;
/// Whether only the attributes that are set should change.
@property (assign) BOOL isUpdate;
/// What the program wants to be told of the item.
@property (assign) CSSearchableItemUpdateListenerOptions updateListenerOptions API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
