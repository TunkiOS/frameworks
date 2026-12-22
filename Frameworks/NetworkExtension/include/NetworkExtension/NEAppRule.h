#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEAppRule : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithSigningIdentifier:(nonnull NSString *)signingIdentifier API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (nonnull instancetype)initWithSigningIdentifier:(nonnull NSString *)signingIdentifier designatedRequirement:(nonnull NSString *)designatedRequirement API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly) NSString * _Nonnull matchSigningIdentifier API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NSString *matchDesignatedRequirement API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nullable) NSString *matchPath API_AVAILABLE(ios(9.3), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSArray *matchDomains API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nullable) NSArray<NEAppRule *> *matchTools API_AVAILABLE(macos(10.15.4)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#else
int (id);
#endif

#ifdef __cplusplus
}
#endif
