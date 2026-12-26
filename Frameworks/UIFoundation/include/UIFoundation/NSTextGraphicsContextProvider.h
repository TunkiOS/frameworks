#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

// How text finds the context it draws in and the color class it draws with.
// A framework over this one (SwiftUICore is one) names a class that answers
// for it. No public header of AppKit's or UIKit's declares these: the names
// and types are those the Objective-C runtime lists on macOS 27.0.

/// A context text is drawn in.
@protocol NSTextGraphicsContext <NSObject>
/// The Core Graphics context, or nil when nothing is being drawn.
@property (readonly, nullable) CGContextRef CGContext;
/// Whether the context's origin is at its top.
@property (readonly, getter=isFlipped) BOOL flipped;
/// Whether what is drawn goes to a screen.
@property (readonly, getter=isDrawingToScreen) BOOL drawingToScreen;
/// The context being drawn in for a kind of framework.
+ (nullable id<NSTextGraphicsContext>)graphicsContextForApplicationFrameworkContext:(NSInteger)context;
@end

/// A class that finds the context text is drawn in.
@protocol NSTextGraphicsContextProvider <NSObject>
/// The context being drawn in for a kind of framework: 1 is UIKit, and the other numbers AppKit.
+ (nullable id<NSTextGraphicsContext>)graphicsContextForApplicationFrameworkContext:(NSInteger)context;
@optional
/// The color class of a kind of framework.
+ (nullable Class)colorClassForApplicationFrameworkContext:(NSInteger)context;
@end

/// Holds the process's one provider class.
@interface NSTextGraphicsContextProvider : NSObject
/// The provider class: the one set, or the standard one when none was set before this was first asked.
@property (class) Class textGraphicsContextProviderClass;
/// Whether colors are asked of the provider class: true for the standard one only.
@property (class, readonly) BOOL textGraphicsContextProviderClassRespondsToColorQuery;
/// The provider class, which is also the class of the contexts.
@property (class) Class textGraphicsContextClass;
/// The color class text is drawn with when nothing names another.
+ (nullable Class)__defaultColorClass;
/// Runs a block, through the context when it has a way of its own to become the current one.
+ (void)setCurrentTextGraphicsContext:(nullable id)context duringBlock:(void (NS_NOESCAPE ^)(void))block;
@end

NS_ASSUME_NONNULL_END
