#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Which way up the device is held.
typedef NS_ENUM(NSInteger, UIDeviceOrientation) {
    /// Not known: the device is not reporting its orientation.
    UIDeviceOrientationUnknown,
    /// Upright.
    UIDeviceOrientationPortrait,
    /// Upside down.
    UIDeviceOrientationPortraitUpsideDown,
    /// On its side, turned to the left.
    UIDeviceOrientationLandscapeLeft,
    /// On its side, turned to the right.
    UIDeviceOrientationLandscapeRight,
    /// Lying flat, screen up.
    UIDeviceOrientationFaceUp,
    /// Lying flat, screen down.
    UIDeviceOrientationFaceDown,
};

/// Which way up the interface is drawn. The landscape values are the
/// device's swapped: turning the device left turns the interface right.
typedef NS_ENUM(NSInteger, UIInterfaceOrientation) {
    /// Not known.
    UIInterfaceOrientationUnknown = UIDeviceOrientationUnknown,
    /// Upright.
    UIInterfaceOrientationPortrait = UIDeviceOrientationPortrait,
    /// Upside down.
    UIInterfaceOrientationPortraitUpsideDown = UIDeviceOrientationPortraitUpsideDown,
    /// Sideways, its top at the left.
    UIInterfaceOrientationLandscapeLeft = UIDeviceOrientationLandscapeRight,
    /// Sideways, its top at the right.
    UIInterfaceOrientationLandscapeRight = UIDeviceOrientationLandscapeLeft,
};

/// A set of interface orientations, one bit for each.
typedef NS_OPTIONS(NSUInteger, UIInterfaceOrientationMask) {
    /// Upright.
    UIInterfaceOrientationMaskPortrait = (1 << UIInterfaceOrientationPortrait),
    /// Sideways, top at the left.
    UIInterfaceOrientationMaskLandscapeLeft = (1 << UIInterfaceOrientationLandscapeLeft),
    /// Sideways, top at the right.
    UIInterfaceOrientationMaskLandscapeRight = (1 << UIInterfaceOrientationLandscapeRight),
    /// Upside down.
    UIInterfaceOrientationMaskPortraitUpsideDown = (1 << UIInterfaceOrientationPortraitUpsideDown),
    /// Both sideways orientations.
    UIInterfaceOrientationMaskLandscape = (UIInterfaceOrientationMaskLandscapeLeft | UIInterfaceOrientationMaskLandscapeRight),
    /// Every orientation.
    UIInterfaceOrientationMaskAll = (UIInterfaceOrientationMaskPortrait | UIInterfaceOrientationMaskLandscape | UIInterfaceOrientationMaskPortraitUpsideDown),
    /// Every orientation but upside down.
    UIInterfaceOrientationMaskAllButUpsideDown = (UIInterfaceOrientationMaskPortrait | UIInterfaceOrientationMaskLandscape),
};

/// Whether the device stands upright or upside down.
static inline BOOL UIDeviceOrientationIsPortrait(UIDeviceOrientation value) {
    return value == UIDeviceOrientationPortrait || value == UIDeviceOrientationPortraitUpsideDown;
}
/// Whether the device is on one of its sides.
static inline BOOL UIDeviceOrientationIsLandscape(UIDeviceOrientation value) {
    return value == UIDeviceOrientationLandscapeLeft || value == UIDeviceOrientationLandscapeRight;
}
/// Whether the device lies flat.
static inline BOOL UIDeviceOrientationIsFlat(UIDeviceOrientation value) {
    return value == UIDeviceOrientationFaceUp || value == UIDeviceOrientationFaceDown;
}
/// Whether the device's orientation is one an interface can take.
static inline BOOL UIDeviceOrientationIsValidInterfaceOrientation(UIDeviceOrientation value) {
    return UIDeviceOrientationIsPortrait(value) || UIDeviceOrientationIsLandscape(value);
}
/// Whether the interface is upright or upside down.
static inline BOOL UIInterfaceOrientationIsPortrait(UIInterfaceOrientation value) {
    return value == UIInterfaceOrientationPortrait || value == UIInterfaceOrientationPortraitUpsideDown;
}
/// Whether the interface is sideways.
static inline BOOL UIInterfaceOrientationIsLandscape(UIInterfaceOrientation value) {
    return value == UIInterfaceOrientationLandscapeLeft || value == UIInterfaceOrientationLandscapeRight;
}

NS_ASSUME_NONNULL_END
