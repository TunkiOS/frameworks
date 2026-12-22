#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *BCParameterName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("BCChatAction.Parameter")));

#ifdef __cplusplus
extern "C" {
#endif

extern const BCParameterName _Nonnull BCParameterNameIntent API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1));
extern const BCParameterName _Nonnull BCParameterNameGroup API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1));
extern const BCParameterName _Nonnull BCParameterNameBody API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1));

API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1))
@interface BCChatAction : NSObject
+ (void)openTranscript:(nonnull NSString *)businessIdentifier intentParameters:(nonnull NSDictionary<BCParameterName,NSString *> *)intentParameters __attribute__((swift_name("openTranscript(businessIdentifier:intentParameters:)"))) API_DEPRECATED("No longer supported.", macos(10.13.4, 13.0), ios(11.3, 16.1));
@end

#ifdef __cplusplus
}
#endif
