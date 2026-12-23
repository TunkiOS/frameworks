#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A context whose root layer the display server shows, and that a layer
/// host shows by the context's id. Contexts are found by id in this process;
/// invalidating one drops its layer and leaves it listed.
@interface CAContext : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// Makes a context with an id of its own.
- (instancetype)initRemoteWithOptions:(nullable NSDictionary *)options NS_SWIFT_NAME(init(remoteOptions:));
/// Makes a context with an id of its own.
+ (CAContext *)remoteContextWithOptions:(nullable NSDictionary *)options;
/// Makes a context over a connection to the display server.
+ (CAContext *)contextWithCGSConnection:(uint32_t)connection options:(nullable NSDictionary *)options NS_SWIFT_NAME(context(cgsConnection:options:));
/// The live context with an id.
+ (nullable CAContext *)contextWithId:(uint32_t)contextId NS_SWIFT_NAME(context(id:));
/// Every live context.
+ (NSArray<CAContext *> *)allContexts;

/// The context's id, a 32-bit number.
@property (readonly) uint32_t contextId;
/// Whether the context has not been invalidated.
@property (readonly, getter=isValid) BOOL valid;
/// The options it was made with.
@property (nullable, readonly) NSDictionary *options;
/// The root layer that is shown.
@property (nullable, strong) CALayer *layer;
/// The color space the layers are shown in; device RGB at first.
@property (nullable) CGColorSpaceRef colorSpace;
/// Whether what it shows is kept from screen captures.
@property (getter=isSecure) BOOL secure;
/// The level it is shown at, above or below other contexts.
@property float level;
/// The events it receives.
@property uint32_t eventMask;
/// A note about the context.
@property (nullable, strong) id annotation;
/// Data carried with the context.
@property (nullable, strong) id payload;

/// Drops the root layer; the context stays, with its id.
- (void)invalidate;

@end

NS_ASSUME_NONNULL_END
