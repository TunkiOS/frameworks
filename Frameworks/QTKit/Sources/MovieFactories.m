// Movies of the class a factory method was sent to, which Swift can make only for classes it
// knows have the initializer.
#import <QTKit/QTKit.h>

typedef NS_ENUM(NSInteger, QTKitMovieSource) {
    QTKitMovieSourceFile, QTKitMovieSourceURL, QTKitMovieSourceReference, QTKitMovieSourcePasteboard, QTKitMovieSourceData, QTKitMovieSourceAttributes,
};

__attribute__((visibility("hidden"), ns_returns_retained)) id QTKitMakeMovie(Class class, QTKitMovieSource source, id value, NSError **error);

id QTKitMakeMovie(Class class, QTKitMovieSource source, id value, NSError **error) {
    QTMovie *movie = [class alloc];
    switch (source) {
        case QTKitMovieSourceFile: return [movie initWithFile:value error:error];
        case QTKitMovieSourceURL: return [movie initWithURL:value error:error];
        case QTKitMovieSourceReference: return [movie initWithDataReference:value error:error];
        case QTKitMovieSourcePasteboard: return [movie initWithPasteboard:value error:error];
        case QTKitMovieSourceData: return [movie initWithData:value error:error];
        case QTKitMovieSourceAttributes: return [movie initWithAttributes:value error:error];
    }
    return nil;
}
