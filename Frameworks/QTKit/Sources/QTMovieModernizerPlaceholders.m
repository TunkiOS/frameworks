// The members of QTMovieModernizer.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTMovieModernizer

@dynamic sourceURL, destinationURL, outputFormat, error, status;

- (instancetype)initWithSourceURL:(NSURL *)source destinationURL:(NSURL *)destination { QTKitPlaceholder("-[QTMovieModernizer initWithSourceURL:destinationURL:]"); }
+ (BOOL)requiresModernization:(NSURL *)source error:(NSError **)outError { QTKitPlaceholder("+[QTMovieModernizer requiresModernization:error:]"); }
- (void)modernizeWithCompletionHandler:(void (^)(void))handler { QTKitPlaceholder("-[QTMovieModernizer modernizeWithCompletionHandler:]"); }
- (void)cancel { QTKitPlaceholder("-[QTMovieModernizer cancel]"); }
- (NSURL *)sourceURL { QTKitPlaceholder("-[QTMovieModernizer sourceURL]"); }
- (NSURL *)destinationURL { QTKitPlaceholder("-[QTMovieModernizer destinationURL]"); }
- (NSString *)outputFormat { QTKitPlaceholder("-[QTMovieModernizer outputFormat]"); }
- (void)setOutputFormat:(NSString *)outputFormat { QTKitPlaceholder("-[QTMovieModernizer setOutputFormat:]"); }
- (NSError *)error { QTKitPlaceholder("-[QTMovieModernizer error]"); }
- (QTMovieModernizerStatus)status { QTKitPlaceholder("-[QTMovieModernizer status]"); }
- (void)setStatus:(QTMovieModernizerStatus)status { QTKitPlaceholder("-[QTMovieModernizer setStatus:]"); }

@end
