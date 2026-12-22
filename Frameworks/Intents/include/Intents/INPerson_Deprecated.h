#pragma once
#include <os/availability.h>
#import <Intents/INPerson.h>

/// Older ways for the person.
@interface INPerson(Deprecated)
/// The handle.
@property (readonly, copy, atomic, nullable) NSString *handle API_DEPRECATED("No longer supported.", ios(10.0, 10.0), macos(10.12, 10.12)) API_UNAVAILABLE(tvos, watchos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle nameComponents:(nonnull NSPersonNameComponents *)nameComponents contactIdentifier:(nullable NSString *)contactIdentifier API_DEPRECATED("No longer supported.", ios(10.0, 10.0), macos(10.12, 10.12)) API_UNAVAILABLE(watchos, tvos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle displayName:(nullable NSString *)displayName contactIdentifier:(nullable NSString *)contactIdentifier API_DEPRECATED("No longer supported.", ios(10.0, 10.0), macos(10.12, 10.12)) API_UNAVAILABLE(watchos, tvos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithHandle:(nonnull NSString *)handle nameComponents:(nullable NSPersonNameComponents *)nameComponents displayName:(nullable NSString *)displayName image:(nullable INImage *)image contactIdentifier:(nullable NSString *)contactIdentifier API_DEPRECATED("No longer supported.", ios(10.0, 10.0), macos(10.12, 10.12)) API_UNAVAILABLE(watchos, tvos);
@end
