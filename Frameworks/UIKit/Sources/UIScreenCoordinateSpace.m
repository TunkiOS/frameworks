#import <UIKit/UIKit.h>

// QUIRK: a screen is a coordinate space at run time, though the SDK's header does not say so;
// observed with +conformsToProtocol: on Mac Catalyst 27.0, pinned by testScreenModes. The class
// adopts the protocol here, out of the header. Nothing turns the screen, so its own space and its
// fixed space convert alike, and these hand the work to the fixed space.
@interface UIScreen (UIScreenCoordinateSpace) <UICoordinateSpace>
@end

@implementation UIScreen (UIScreenCoordinateSpace)

- (CGPoint)convertPoint:(CGPoint)point toCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace {
    return [self.fixedCoordinateSpace convertPoint:point toCoordinateSpace:coordinateSpace];
}

- (CGPoint)convertPoint:(CGPoint)point fromCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace {
    return [self.fixedCoordinateSpace convertPoint:point fromCoordinateSpace:coordinateSpace];
}

- (CGRect)convertRect:(CGRect)rect toCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace {
    return [self.fixedCoordinateSpace convertRect:rect toCoordinateSpace:coordinateSpace];
}

- (CGRect)convertRect:(CGRect)rect fromCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace {
    return [self.fixedCoordinateSpace convertRect:rect fromCoordinateSpace:coordinateSpace];
}

@end
