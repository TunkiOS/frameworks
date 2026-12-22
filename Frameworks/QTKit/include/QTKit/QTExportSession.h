#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

@protocol QTExportSessionDelegate;
@class QTExportOptions, QTMovie;

NS_ASSUME_NONNULL_BEGIN

@interface QTExportSession : NSObject
@property (nullable, assign) id<QTExportSessionDelegate> delegate;
@property (copy, readonly) QTExportOptions *exportOptions;
@property (readonly) double progress;
@property (readonly, getter=isRunning) BOOL running;
@property (readonly, getter=isFinished) BOOL finished;
@property (readonly, getter=isCancelled) BOOL cancelled;
- (nullable instancetype)initWithMovie:(QTMovie *)movie exportOptions:(QTExportOptions *)exportOptions outputURL:(NSURL *)outputURL error:(NSError **)outError;
- (void)run;
- (void)cancel;
- (BOOL)waitUntilFinished:(NSError **)error;
- (nullable NSString *)localizedExportSessionOutputSummary;
@end

@protocol QTExportSessionDelegate <NSObject>
@optional
- (void)exportSessionDidSucceed:(QTExportSession *)exportSession;
- (void)exportSession:(QTExportSession *)exportSession didFailWithError:(NSError *)error;
- (void)exportSessionWasCancelled:(QTExportSession *)exportSession;
- (void)exportSession:(QTExportSession *)exportSession didReachProgress:(double)progress;
@end

NS_ASSUME_NONNULL_END
