// The members of QTExportSession.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTExportSession

@dynamic delegate, exportOptions, progress, running, finished, cancelled;

- (instancetype)initWithMovie:(QTMovie *)movie exportOptions:(QTExportOptions *)exportOptions outputURL:(NSURL *)outputURL error:(NSError **)outError { QTKitPlaceholder("-[QTExportSession initWithMovie:exportOptions:outputURL:error:]"); }
- (void)run { QTKitPlaceholder("-[QTExportSession run]"); }
- (void)cancel { QTKitPlaceholder("-[QTExportSession cancel]"); }
- (BOOL)waitUntilFinished:(NSError **)error { QTKitPlaceholder("-[QTExportSession waitUntilFinished:]"); }
- (NSString *)localizedExportSessionOutputSummary { QTKitPlaceholder("-[QTExportSession localizedExportSessionOutputSummary]"); }
- (id<QTExportSessionDelegate>)delegate { QTKitPlaceholder("-[QTExportSession delegate]"); }
- (void)setDelegate:(id<QTExportSessionDelegate>)delegate { QTKitPlaceholder("-[QTExportSession setDelegate:]"); }
- (QTExportOptions *)exportOptions { QTKitPlaceholder("-[QTExportSession exportOptions]"); }
- (double)progress { QTKitPlaceholder("-[QTExportSession progress]"); }
- (BOOL)isRunning { QTKitPlaceholder("-[QTExportSession isRunning]"); }
- (BOOL)isFinished { QTKitPlaceholder("-[QTExportSession isFinished]"); }
- (BOOL)isCancelled { QTKitPlaceholder("-[QTExportSession isCancelled]"); }

@end
