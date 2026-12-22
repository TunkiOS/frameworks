#import <QuartzCore/QuartzCore.h>
#import <QTKit/QTKitDefines.h>

@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

/// A layer whose contents are the picture of a movie.
@interface QTMovieLayer : CALayer
/// A layer that shows a movie, which starts playing.
+ (nullable id)layerWithMovie:(QTMovie *)movie;
/// Shows a movie, and plays it from its start at its own rate.
- (nullable instancetype)initWithMovie:(QTMovie *)movie;
/// Shows another movie, or none, without starting or stopping it.
- (void)setMovie:(nullable QTMovie *)movie;
/// The movie the layer shows.
- (nullable QTMovie *)movie;
@end

NS_ASSUME_NONNULL_END
