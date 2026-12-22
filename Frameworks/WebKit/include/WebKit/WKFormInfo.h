#pragma once
#include <os/availability.h>
#include <WebKit/WKFoundation.h>
#ifdef __OBJC__

@class WKFrameInfo;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0))
@interface WKFormInfo : NSObject
@property (readonly, nonatomic) WKFrameInfo * _Nonnull targetFrame;
@property (readonly, nonatomic) WKFrameInfo * _Nonnull sourceFrame;
@property (readonly, nonatomic) NSURL * _Nonnull submissionURL;
@property (readonly, nonatomic) NSString * _Nonnull httpMethod;
@property (readonly, nonatomic) NSDictionary<NSString *,NSString *> * _Nonnull formValues;
@end

#endif

#ifdef __cplusplus
}
#endif
