#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What there is to know about an item.
API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet : NSObject <NSCopying, NSSecureCoding>
/// Makes a set for an item of a type, which is given by its identifier.
- (nonnull instancetype)initWithItemContentType:(nonnull NSString *)itemContentType API_DEPRECATED("No longer supported.", macos(10.11, 100000), ios(9.0, 100000), visionos(1.0, 100000)) API_UNAVAILABLE(tvos, watchos);
/// Makes a set for an item of a type.
- (nonnull instancetype)initWithContentType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), ios(14.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// Text in several languages.
API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSLocalizedString : NSString
/// Makes one from texts by their languages.
- (nonnull instancetype)initWithLocalizedStrings:(nonnull NSDictionary *)localizedStrings;
/// The text in the user's language.
- (nonnull NSString *)localizedString;
@end

/// An attribute of the program's own.
API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSCustomAttributeKey : NSObject <NSCopying, NSSecureCoding>
/// Not for programs: an attribute needs a name.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes an attribute that can be searched for, or returns nil if the name isn't valid.
- (nullable instancetype)initWithKeyName:(nonnull NSString *)keyName;
/// Makes an attribute, or returns nil if the name isn't valid.
- (nullable instancetype)initWithKeyName:(nonnull NSString *)keyName searchable:(BOOL)searchable searchableByDefault:(BOOL)searchableByDefault unique:(BOOL)unique multiValued:(BOOL)multiValued __attribute__((objc_designated_initializer));
/// The name.
@property (readonly) NSString * _Nonnull keyName;
/// Whether it can be searched for.
@property (readonly, getter=isSearchable) BOOL searchable;
/// Whether it is searched even if a query doesn't name it.
@property (readonly, getter=isSearchableByDefault) BOOL searchableByDefault;
/// Whether values that are the same are kept only once.
@property (readonly, getter=isUnique) BOOL unique;
/// Whether it is likely to have several values.
@property (readonly, getter=isMultiValued) BOOL multiValued;
@end

/// Attributes of the program's own.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSCustomAttributes)
/// Sets the value of an attribute.
- (void)setValue:(nullable id<NSSecureCoding>)value forCustomKey:(nonnull CSCustomAttributeKey *)key;
/// The value of an attribute.
- (nullable id<NSSecureCoding>)valueForCustomKey:(nonnull CSCustomAttributeKey *)key;
@end

/// An activity can be found too.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface NSUserActivity(CSSearchableItemAttributeSet)
/// What there is to know about what the user does.
@property (copy, nullable) CSSearchableItemAttributeSet *contentAttributeSet;
@end

#ifdef __cplusplus
}
#endif

#import <CoreSpotlight/CSSearchableItemAttributeSet_Categories.h>
