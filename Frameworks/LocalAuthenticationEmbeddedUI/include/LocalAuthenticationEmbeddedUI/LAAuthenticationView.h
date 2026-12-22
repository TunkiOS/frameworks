#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>

@class LAContext;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface LAAuthenticationView : NSView
- (nonnull instancetype)initWithFrame:(NSRect)frameRect __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable));
- (nonnull instancetype)initWithContext:(nonnull LAContext *)context API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (nonnull instancetype)initWithContext:(nonnull LAContext *)context controlSize:(NSControlSize)controlSize API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly, nonatomic) LAContext *context API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic) NSControlSize controlSize API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
