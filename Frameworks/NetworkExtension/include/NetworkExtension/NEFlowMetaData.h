#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos, tvos)
@interface NEFlowMetaData : NSObject <NSCopying, NSSecureCoding>
@property (readonly) NSData * _Nonnull sourceAppUniqueIdentifier API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (readonly) NSString * _Nonnull sourceAppSigningIdentifier API_AVAILABLE(ios(9.0), macos(10.11)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nullable) NSData *sourceAppAuditToken API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nullable) NSUUID *filterFlowIdentifier API_AVAILABLE(macos(10.15.4)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
