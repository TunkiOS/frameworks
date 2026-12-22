#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)initWithItemContentType:(nonnull NSString *)itemContentType API_DEPRECATED("No longer supported.", macos(10.11, 100000), ios(9.0, 100000), visionos(1.0, 100000)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithContentType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), ios(14.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSLocalizedString : NSString
- (nonnull instancetype)initWithLocalizedStrings:(nonnull NSDictionary *)localizedStrings;
- (nonnull NSString *)localizedString;
@end

API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSCustomAttributeKey : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithKeyName:(nonnull NSString *)keyName;
- (nullable instancetype)initWithKeyName:(nonnull NSString *)keyName searchable:(BOOL)searchable searchableByDefault:(BOOL)searchableByDefault unique:(BOOL)unique multiValued:(BOOL)multiValued __attribute__((objc_designated_initializer));
@property (readonly) NSString * _Nonnull keyName;
@property (readonly, getter=isSearchable) BOOL searchable;
@property (readonly, getter=isSearchableByDefault) BOOL searchableByDefault;
@property (readonly, getter=isUnique) BOOL unique;
@property (readonly, getter=isMultiValued) BOOL multiValued;
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSCustomAttributes)
- (void)setValue:(nullable id<NSSecureCoding>)value forCustomKey:(nonnull CSCustomAttributeKey *)key;
- (nullable id<NSSecureCoding>)valueForCustomKey:(nonnull CSCustomAttributeKey *)key;
@end

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface NSUserActivity(CSSearchableItemAttributeSet)
@property (copy, nullable) CSSearchableItemAttributeSet *contentAttributeSet;
@end

#ifdef __cplusplus
}
#endif

#import <CoreSpotlight/CSSearchableItemAttributeSet_Categories.h>
