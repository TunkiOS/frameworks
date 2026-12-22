#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NEURLFilterVerdict : NSInteger;
typedef enum NEURLFilterVerdict NEURLFilterVerdict;

enum __attribute__((swift_name("NEURLFilter.Verdict"))) API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) NEURLFilterVerdict : NSInteger {
    NEURLFilterVerdictUnknown = 1,
    NEURLFilterVerdictAllow = 2,
    NEURLFilterVerdictDeny = 3
};
#else

enum __attribute__((swift_name("NEURLFilter.Verdict"))) API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) {
    NEURLFilterVerdictUnknown = 1,
    NEURLFilterVerdictAllow = 2,
    NEURLFilterVerdictDeny = 3
};
#endif
#ifdef __OBJC__

@interface NEURLFilter : NSObject
+ (void)verdictForURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(NEURLFilterVerdict))completionHandler API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
@end

#else
int (id);
#endif

#ifdef __cplusplus
}
#endif
