#pragma once
#import <Foundation/Foundation.h>
#import <TargetConditionals.h>
// Inside a Swift package the color classes are only named, so that this
// module does not need the other frameworks' headers.
#if SWIFT_PACKAGE
#if TARGET_OS_OSX
@class NSColor;
#else
@class UIColor;
#endif
#elif TARGET_OS_OSX
#import <AppKit/AppKit.h>
#else
#import <UIKit/UIKit.h>
#endif

/// Visibility of the framework's public classes and data.
#ifdef __cplusplus
#define SK_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define SK_EXPORT extern __attribute__((visibility("default")))
#endif

/// The platform's color class: NSColor on macOS and UIColor elsewhere.
#if TARGET_OS_OSX
#define SKColor NSColor
#else
#define SKColor UIColor
#endif
