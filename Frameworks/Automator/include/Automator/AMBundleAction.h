#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Automator/AMAction.h>

@class NSView;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface AMBundleAction : AMAction <NSCopying, NSSecureCoding> {
@private
    NSView *_view;
    NSBundle *_bundle;
    NSArray *_topLevelObjects;
    id _reserved;
    id _reserved2;
    id _reserved3;
    id _reserved4;
}
- (void)awakeFromBundle API_UNAVAILABLE(ios);
@property (readonly, nonatomic) BOOL hasView API_UNAVAILABLE(ios);
@property (readonly, nonatomic, strong, nullable) NSView *view API_UNAVAILABLE(ios);
@property (readonly, nonatomic, strong) NSBundle * _Nonnull bundle API_UNAVAILABLE(ios);
@property (nonatomic, strong, nullable) NSMutableDictionary<NSString *,id> *parameters API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
