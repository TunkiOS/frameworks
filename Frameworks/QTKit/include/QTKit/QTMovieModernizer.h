#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, QTMovieModernizerStatus) {
    QTMovieModernizerStatusUnknown = 0,
    QTMovieModernizerStatusPreparing = 1,
    QTMovieModernizerStatusRunning = 2,
    QTMovieModernizerStatusCancelled = 3,
    QTMovieModernizerStatusFailed = 4,
    QTMovieModernizerStatusCompletedWithSuccess = 5,
    QTMovieModernizerStatusNotRequired = 6,
};

QTKIT_EXTERN NSString * const QTMovieModernizerOutputFormat_H264;
QTKIT_EXTERN NSString * const QTMovieModernizerOutputFormat_AppleProRes422;
QTKIT_EXTERN NSString * const QTMovieModernizerOutputFormat_AppleProRes4444;

@interface QTMovieModernizer : NSObject
- (nullable instancetype)initWithSourceURL:(NSURL *)source destinationURL:(NSURL *)destination;
+ (BOOL)requiresModernization:(NSURL *)source error:(NSError **)outError;
- (void)modernizeWithCompletionHandler:(nullable void (^)(void))handler;
- (void)cancel;
@property (nonatomic, copy, readonly) NSURL *sourceURL;
@property (nonatomic, copy, readonly) NSURL *destinationURL;
@property (nonatomic, copy) NSString *outputFormat;
@property (readonly, nullable) NSError *error;
@property (assign) QTMovieModernizerStatus status;
@end

NS_ASSUME_NONNULL_END
