#import <AppKit/NSImageRep.h>

NS_ASSUME_NONNULL_BEGIN

/// A picture drawn by a block or by a delegate each time it is drawn.
@interface NSCustomImageRep : NSImageRep

/// A picture of a size that the block draws into a rectangle of that size.
- (instancetype)initWithSize:(NSSize)size flipped:(BOOL)drawingHandlerShouldBeCalledWithFlippedContext drawingHandler:(BOOL (^)(NSRect dstRect))drawingHandler;
/// The block that draws.
@property (nullable, readonly, copy) BOOL (^drawingHandler)(NSRect);
/// A picture that the delegate draws when sent the selector with the representation.
- (instancetype)initWithDrawSelector:(SEL)selector delegate:(id)delegate;
/// The selector sent to the delegate.
@property (nullable, readonly) SEL drawSelector;
/// What draws the picture.
@property (nullable, readonly, weak) id delegate;

@end

NS_ASSUME_NONNULL_END
