// The members of QTMovieLayer.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTMovieLayer

+ (id)layerWithMovie:(QTMovie *)movie { QTKitPlaceholder("+[QTMovieLayer layerWithMovie:]"); }
- (instancetype)initWithMovie:(QTMovie *)movie { QTKitPlaceholder("-[QTMovieLayer initWithMovie:]"); }
- (void)setMovie:(QTMovie *)movie { QTKitPlaceholder("-[QTMovieLayer setMovie:]"); }
- (QTMovie *)movie { QTKitPlaceholder("-[QTMovieLayer movie]"); }

@end
