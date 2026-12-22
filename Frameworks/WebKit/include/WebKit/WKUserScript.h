#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>

@class WKContentWorld;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) WKUserScriptInjectionTime : NSInteger;
typedef enum WKUserScriptInjectionTime WKUserScriptInjectionTime;

enum API_AVAILABLE(macos(10.10), ios(8.0)) WKUserScriptInjectionTime : NSInteger {
    WKUserScriptInjectionTimeAtDocumentStart,
    WKUserScriptInjectionTimeAtDocumentEnd
};

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKUserScript : NSObject <NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull source;
@property (readonly, nonatomic) WKUserScriptInjectionTime injectionTime;
@property (readonly, getter=isForMainFrameOnly, nonatomic) BOOL forMainFrameOnly;
- (nonnull instancetype)initWithSource:(nonnull NSString *)source injectionTime:(WKUserScriptInjectionTime)injectionTime forMainFrameOnly:(BOOL)forMainFrameOnly;
- (nonnull instancetype)initWithSource:(nonnull NSString *)source injectionTime:(WKUserScriptInjectionTime)injectionTime forMainFrameOnly:(BOOL)forMainFrameOnly inContentWorld:(nonnull WKContentWorld *)contentWorld API_AVAILABLE(macos(11.0), ios(14.0));
@end

#ifdef __cplusplus
}
#endif
