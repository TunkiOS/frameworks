#pragma once
#include <os/availability.h>
#import <LinkPresentation/LPFoundation.h>
#import <AppKit/AppKit.h>

@class LPLinkMetadata;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface LPLinkView : NSView
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable));
- (void)encodeWithCoder:(nonnull NSCoder *)coder __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL;
- (nonnull instancetype)initWithMetadata:(nonnull LPLinkMetadata *)metadata;
@property (copy, nonatomic) LPLinkMetadata * _Nonnull metadata;
@end

#ifdef __cplusplus
}
#endif
