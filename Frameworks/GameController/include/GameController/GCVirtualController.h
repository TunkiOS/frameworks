#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#import <Foundation/Foundation.h>

#if TARGET_OS_IOS && !TARGET_OS_VISION
#import <CoreGraphics/CoreGraphics.h>

@class GCController;
@class UIBezierPath;

/// Which elements a virtual controller has, and whether the framework draws them.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos) API_UNAVAILABLE(visionos)
__attribute__((swift_name("GCVirtualController.Configuration")))
@interface GCVirtualControllerConfiguration : NSObject
/// The names of the elements, such as `GCInputButtonA`.
@property (strong, nonatomic) NSSet<NSString *> *_Nonnull elements;
/// Whether nothing is drawn, for a program that has controls of its own.
@property (nonatomic, getter=isHidden) BOOL hidden API_AVAILABLE(ios(17.0));
@end

/// How one element of a virtual controller looks and works.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos) API_UNAVAILABLE(visionos)
__attribute__((swift_name("GCVirtualController.ElementConfiguration")))
@interface GCVirtualControllerElementConfiguration : NSObject
/// Whether the element isn't drawn.
@property (nonatomic, getter=isHidden) BOOL hidden;
/// A shape in place of the usual one.
@property (strong, nonatomic, nullable) UIBezierPath *path;
/// Whether a stick or a pad tells how the finger moves, as a touchpad does.
@property (nonatomic) BOOL actsAsTouchpad;
@end

/// A controller without a device, which controls on the screen or the program itself move.
__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, tvos) API_UNAVAILABLE(visionos)
@interface GCVirtualController : NSObject
+ (nonnull instancetype)new NS_UNAVAILABLE;
- (nonnull instancetype)init NS_UNAVAILABLE;
/// A virtual controller, which isn't connected yet.
+ (nonnull GCVirtualController *)virtualControllerWithConfiguration:(nonnull GCVirtualControllerConfiguration *)configuration;
/// A virtual controller, which isn't connected yet.
- (nonnull instancetype)initWithConfiguration:(nonnull GCVirtualControllerConfiguration *)configuration __attribute__((objc_designated_initializer));
/// Connects the controller, and then tells whether it worked.
- (void)connectWithReplyHandler:(void (^_Nullable)(NSError *_Nullable error))reply __attribute__((swift_async_name("connect()")));
/// Disconnects the controller.
- (void)disconnect;
/// The controller that games see, while it is connected.
@property (readonly, nonatomic, nullable) GCController *controller;
/// Asks a block for the configuration of an element, given the one it has.
- (void)updateConfigurationForElement:(nonnull NSString *)element configuration:(NS_NOESCAPE GCVirtualControllerElementConfiguration *_Nonnull (^_Nonnull)(GCVirtualControllerElementConfiguration *_Nonnull configuration))config;
/// Presses a button, from 0 to 1.
- (void)setValue:(CGFloat)value forButtonElement:(nonnull NSString *)element API_AVAILABLE(ios(17.0));
/// Moves a pad or a stick, from -1 to 1.
- (void)setPosition:(CGPoint)position forDirectionPadElement:(nonnull NSString *)element API_AVAILABLE(ios(17.0));
@end
#endif
