#import "Bridge.h"

@interface BADownloadManager () <NSURLSessionDownloadDelegate>
@end

static BOOL Fail(NSInteger code, NSError **error) {
    if (code && error) *error = [NSError errorWithDomain:BAErrorDomain code:code userInfo:nil];
    return !code;
}

/// Loads the downloads in this program, so that they end with it. The delegate is called on the session's queue.
@implementation BADownloadManager {
    // These are used while the manager is locked.
    id _list;
    NSMutableDictionary<NSString *, BADownload *> *_downloads;
    NSMutableDictionary<NSString *, NSURLSessionDownloadTask *> *_tasks;
    NSURLSession *_session;
    dispatch_queue_t _control;
}

+ (BADownloadManager *)sharedManager {
    static BADownloadManager *manager;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ manager = [(id)[self alloc] initShared]; });
    return manager;
}

- (instancetype)initShared {
    if ((self = [super init])) {
        _list = BANewDownloads();
        _downloads = [NSMutableDictionary dictionary];
        _tasks = [NSMutableDictionary dictionary];
        _control = dispatch_queue_create("BackgroundAssets.control", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

// MARK: The list

- (NSArray<BADownload *> *)fetchCurrentDownloads:(NSError **)error {
    @synchronized(self) {
        NSMutableArray *current = [NSMutableArray array];
        for (NSString *identifier in BAIdentifiers(_list)) [current addObject:_downloads[identifier]];
        return current;
    }
}
- (void)fetchCurrentDownloadsWithCompletionHandler:(void (^)(NSArray<BADownload *> *, NSError *))completionHandler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ completionHandler([self fetchCurrentDownloads:NULL], nil); });
}

- (BOOL)scheduleDownload:(BADownload *)download error:(NSError **)error {
    @synchronized(self) {
        if (!download.request.URL) return Fail(BAErrorCodeDownloadInvalid, error);
        if (!Fail(BASchedule(_list, download.uniqueIdentifier, download.priority, download.isEssential), error)) return NO;
        _downloads[download.uniqueIdentifier] = download;
        download.state = BADownloadStateWaiting;
        [self startNext];
        return YES;
    }
}

- (BOOL)startForegroundDownload:(BADownload *)download error:(NSError **)error {
    @synchronized(self) {
        if (!download.request.URL) return Fail(BAErrorCodeDownloadInvalid, error);
        if (!Fail(BAStartForeground(_list, download.uniqueIdentifier, download.priority, download.isEssential), error)) return NO;
        // One that waited stays the object that was scheduled.
        if (!_downloads[download.uniqueIdentifier]) _downloads[download.uniqueIdentifier] = download;
        [self start:_downloads[download.uniqueIdentifier]];
        return YES;
    }
}

- (BOOL)cancelDownload:(BADownload *)download error:(NSError **)error {
    @synchronized(self) {
        BADownload *current = _downloads[download.uniqueIdentifier];
        NSURLSessionTask *task = _tasks[download.uniqueIdentifier];
        if (!Fail(BARemove(_list, download.uniqueIdentifier), error)) return NO;
        [self forget:current state:BADownloadStateFailed];
        [task cancel];
        return YES;
    }
}

- (void)startNext {
    NSString *next = BANext(_list);
    if (next) [self start:_downloads[next]];
}

- (void)start:(BADownload *)download {
    if (!_session) {
        NSOperationQueue *queue = [NSOperationQueue new];
        queue.maxConcurrentOperationCount = 1;
        _session = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.defaultSessionConfiguration delegate:self delegateQueue:queue];
    }
    NSURLSessionDownloadTask *task = [_session downloadTaskWithRequest:download.request];
    task.taskDescription = download.uniqueIdentifier;
    _tasks[download.uniqueIdentifier] = task;
    download.state = BADownloadStateDownloading;
    [_session.delegateQueue addOperationWithBlock:^{
        id<BADownloadManagerDelegate> delegate = self.delegate;
        if ([delegate respondsToSelector:@selector(downloadDidBegin:)]) [delegate downloadDidBegin:download];
        [task resume];
    }];
}

/// Takes a download that ended out of the manager, and starts the next one.
- (void)forget:(BADownload *)download state:(BADownloadState)state {
    download.state = state;
    [_downloads removeObjectForKey:download.uniqueIdentifier];
    [_tasks removeObjectForKey:download.uniqueIdentifier];
    [self startNext];
}

/// The download of a task, or nil if it was cancelled.
- (BADownload *)downloadOf:(NSURLSessionTask *)task {
    @synchronized(self) { return task && _tasks[task.taskDescription] == task ? _downloads[task.taskDescription] : nil; }
}

- (void)end:(BADownload *)download state:(BADownloadState)state {
    @synchronized(self) {
        BARemove(_list, download.uniqueIdentifier);
        [self forget:download state:state];
    }
}

// MARK: Exclusive control

/// Only this program has the manager, so that control is a matter of one handler after the other.
- (void)performWithExclusiveControl:(void (^)(BOOL, NSError *))performHandler {
    [self performWithExclusiveControlBeforeDate:NSDate.distantFuture performHandler:performHandler];
}
- (void)performWithExclusiveControlBeforeDate:(NSDate *)date performHandler:(void (^)(BOOL, NSError *))performHandler {
    dispatch_async(_control, ^{
        if (date.timeIntervalSinceNow > 0) return performHandler(YES, nil);
        performHandler(NO, [NSError errorWithDomain:NSPOSIXErrorDomain code:ETIMEDOUT userInfo:nil]);
    });
}

// MARK: The session

- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
 completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))completionHandler {
    BADownload *download = [self downloadOf:task];
    id<BADownloadManagerDelegate> delegate = self.delegate;
    if (download && [delegate respondsToSelector:@selector(download:didReceiveChallenge:completionHandler:)]) {
        [delegate download:download didReceiveChallenge:challenge completionHandler:completionHandler];
    } else {
        completionHandler(NSURLSessionAuthChallengePerformDefaultHandling, nil);
    }
}

- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didWriteData:(int64_t)bytesWritten totalBytesWritten:(int64_t)written
    totalBytesExpectedToWrite:(int64_t)expected {
    BADownload *download = [self downloadOf:task];
    id<BADownloadManagerDelegate> delegate = self.delegate;
    // The app may know the size when the server doesn't say it.
    if (expected < 0 && download.fileSize) expected = (int64_t)download.fileSize;
    if (download && [delegate respondsToSelector:@selector(download:didWriteBytes:totalBytesWritten:totalBytesExpectedToWrite:)]) {
        [delegate download:download didWriteBytes:bytesWritten totalBytesWritten:written totalBytesExpectedToWrite:expected];
    }
}

- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didFinishDownloadingToURL:(NSURL *)location {
    BADownload *download = [self downloadOf:task];
    if (!download) return;
    NSHTTPURLResponse *response = (NSHTTPURLResponse *)task.response;
    if ([response isKindOfClass:NSHTTPURLResponse.class] && response.statusCode >= 400) {
        return [self fail:download with:[NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorBadServerResponse userInfo:nil]];
    }
    // The file stays where the system may delete it for its space.
    NSFileManager *files = NSFileManager.defaultManager;
    NSError *error;
    NSURL *caches = [files URLForDirectory:NSCachesDirectory inDomain:NSUserDomainMask appropriateForURL:nil create:YES error:&error];
    NSURL *folder = [[caches URLByAppendingPathComponent:NSBundle.mainBundle.bundleIdentifier ?: NSProcessInfo.processInfo.processName]
        URLByAppendingPathComponent:@"BackgroundAssets"];
    NSURL *file = [folder URLByAppendingPathComponent:download.uniqueIdentifier];
    if (!caches || ![files createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:nil error:&error]) return [self fail:download with:error];
    [files removeItemAtURL:file error:NULL];
    if (![files moveItemAtURL:location toURL:file error:&error]) return [self fail:download with:error];
    [self end:download state:BADownloadStateFinished];
    id<BADownloadManagerDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(download:finishedWithFileURL:)]) [delegate download:download finishedWithFileURL:file];
}

/// It is called for every task, but those that finished are no longer here.
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
    BADownload *download = [self downloadOf:task];
    if (download && error) [self fail:download with:error];
}

- (void)fail:(BADownload *)download with:(NSError *)error {
    [self end:download state:BADownloadStateFailed];
    id<BADownloadManagerDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(download:failedWithError:)]) [delegate download:download failedWithError:error];
}
@end
