#import <QuartzCore/QuartzCore.h>
#import <QTKit/QTKitDefines.h>

@class QTMovie;

NS_ASSUME_NONNULL_BEGIN

@interface QTMovieLayer : CALayer
+ (nullable id)layerWithMovie:(QTMovie *)movie;
- (nullable instancetype)initWithMovie:(QTMovie *)movie;
- (void)setMovie:(nullable QTMovie *)movie;
- (nullable QTMovie *)movie;
@end

NS_ASSUME_NONNULL_END
