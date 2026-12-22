#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@protocol QTExportSessionDelegate;
@class QTExportOptions, QTMovie;

NS_ASSUME_NONNULL_BEGIN

/// Writes a movie to a new file in one of the ways there are, while the program goes on.
/// A session exports once.
@interface QTExportSession : NSObject
/// Told how the export goes, on the main thread. It is not kept alive.
@property (nullable, weak) id<QTExportSessionDelegate> delegate;
/// What the file is to be.
@property (copy, readonly) QTExportOptions *exportOptions;
/// How much is done, from 0 to 1. It never goes back.
@property (readonly) double progress;
/// Whether it was started and has not stopped yet.
@property (readonly, getter=isRunning) BOOL running;
/// Whether it is over, whether it worked, failed or was cancelled.
@property (readonly, getter=isFinished) BOOL finished;
/// Whether it was cancelled, which it is from when it is asked to stop.
@property (readonly, getter=isCancelled) BOOL cancelled;
/// A session for a movie as it is now: later changes to the movie are not exported. Nil, with
/// an error, if the movie has nothing these options export, or the file cannot be made or is
/// there already.
- (nullable instancetype)initWithMovie:(QTMovie *)movie exportOptions:(QTExportOptions *)exportOptions outputURL:(NSURL *)outputURL error:(NSError **)outError;
/// Starts the export and returns. One that was started or cancelled before is not started again.
- (void)run;
/// Stops the export, or keeps it from starting. It leaves no file.
- (void)cancel;
/// Blocks the thread until the export is over, and says whether it worked, or why not. One that
/// was not started is not waited for, and gives an error.
- (BOOL)waitUntilFinished:(NSError **)error NS_SWIFT_NOTHROW;
/// The size, codecs and rates of the file for this movie, for people to read.
- (nullable NSString *)localizedExportSessionOutputSummary;
@end

/// What a session tells its delegate. One of the first three is the last it hears.
@protocol QTExportSessionDelegate <NSObject>
@optional
/// The file is written.
- (void)exportSessionDidSucceed:(QTExportSession *)exportSession;
/// The export stopped because of an error, and left no file.
- (void)exportSession:(QTExportSession *)exportSession didFailWithError:(NSError *)error;
/// The export was cancelled, and left no file.
- (void)exportSessionWasCancelled:(QTExportSession *)exportSession;
/// More of the movie is exported.
- (void)exportSession:(QTExportSession *)exportSession didReachProgress:(double)progress;
@end

NS_ASSUME_NONNULL_END
