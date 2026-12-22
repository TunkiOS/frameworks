#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Someone who has to do with an item.
API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSPerson : NSObject <NSSecureCoding, NSCopying>
/// Makes a person. The last argument says what kind of addresses the handles are.
- (nonnull instancetype)initWithDisplayName:(nullable NSString *)displayName handles:(nonnull NSArray<NSString *> *)handles handleIdentifier:(nonnull NSString *)handleIdentifier;
/// The name to show.
@property (readonly, nullable) NSString *displayName;
/// Addresses such as phone numbers and email addresses.
@property (readonly) NSArray<NSString *> * _Nonnull handles;
/// The Contacts key that says what kind of addresses they are.
@property (readonly) NSString * _Nonnull handleIdentifier;
/// The person's contact, if there is one.
@property (copy, nullable) NSString *contactIdentifier;
@end

#ifdef __cplusplus
}
#endif
