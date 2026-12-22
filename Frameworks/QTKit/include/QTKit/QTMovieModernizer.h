#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// How far a modernizer is.
typedef NS_ENUM(NSInteger, QTMovieModernizerStatus) {
    /// It has not started.
    QTMovieModernizerStatusUnknown = 0,
    /// It is finding out whether there is anything to convert.
    QTMovieModernizerStatusPreparing = 1,
    /// It is converting.
    QTMovieModernizerStatusRunning = 2,
    /// It was cancelled.
    QTMovieModernizerStatusCancelled = 3,
    /// It could not convert the file; `error` says why.
    QTMovieModernizerStatusFailed = 4,
    /// The new file is written.
    QTMovieModernizerStatusCompletedWithSuccess = 5,
    /// The file plays as it is, so no other was written.
    QTMovieModernizerStatusNotRequired = 6,
};

/// H.264 pictures and AAC sound.
QTKIT_EXTERN NSString * const QTMovieModernizerOutputFormat_H264;
/// ProRes 422 pictures and uncompressed sound.
QTKIT_EXTERN NSString * const QTMovieModernizerOutputFormat_AppleProRes422;
/// ProRes 4444 pictures and uncompressed sound. There is no encoder for it, so a file whose
/// picture has to be converted fails.
QTKIT_EXTERN NSString * const QTMovieModernizerOutputFormat_AppleProRes4444;

/// Makes a new QuickTime movie of a file that AV Foundation cannot play, converting only the
/// tracks it cannot. A modernizer works once.
@interface QTMovieModernizer : NSObject
/// A modernizer of one file into another. Nil if either is not a file's URL.
- (nullable instancetype)initWithSourceURL:(NSURL *)source destinationURL:(NSURL *)destination;
/// Whether a file has a format or a codec that AV Foundation cannot play. NO with an error if it
/// cannot be read.
+ (BOOL)requiresModernization:(NSURL *)source error:(NSError **)outError NS_SWIFT_NOTHROW;
/// Starts converting and returns. The handler is called on another thread once it is over,
/// however it went, or at once if it is already.
- (void)modernizeWithCompletionHandler:(nullable void (^)(void))handler;
/// Stops converting, or keeps it from starting. It leaves no file.
- (void)cancel;
/// The file to convert.
@property (nonatomic, copy, readonly) NSURL *sourceURL;
/// Where the new file goes. It takes the place of none.
@property (nonatomic, copy, readonly) NSURL *destinationURL;
/// What tracks are converted to, `QTMovieModernizerOutputFormat_H264` unless another is set
/// before it starts.
@property (nonatomic, copy) NSString *outputFormat;
/// Why it failed, or nil.
@property (readonly, nullable) NSError *error;
/// How far it is.
@property (assign) QTMovieModernizerStatus status;
@end

NS_ASSUME_NONNULL_END
