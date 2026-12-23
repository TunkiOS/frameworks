#import "Internal.h"

@interface WKDownload () <NSURLSessionDownloadDelegate>
@end

/// Gets a file with a session of its own, whose delegate it is on the main thread.
@implementation WKDownload {
    NSURLSession *_session;
    NSURLSessionDownloadTask *_task;
}

- (instancetype)initWithRequest:(NSURLRequest *)request resumeData:(NSData *)resumeData view:(WKWebView *)view {
    if ((self = [super init])) {
        _webView = view;
        _originatingFrame = [WKFrameInfo mainFrameOfView:view address:view.URL];
        _session = [NSURLSession sessionWithConfiguration:NSURLSessionConfiguration.ephemeralSessionConfiguration delegate:self delegateQueue:NSOperationQueue.mainQueue];
        _task = resumeData ? [_session downloadTaskWithResumeData:resumeData] : [_session downloadTaskWithRequest:request];
        _originalRequest = [request ?: _task.originalRequest copy];
    }
    return self;
}
- (void)start { [_task resume]; }
- (NSProgress *)progress { return _task.progress; }

- (void)cancel:(void (^)(NSData *))completionHandler {
    // The delegate doesn't hear of it, as somebody else does.
    self.delegate = completionHandler ? nil : self.delegate;
    [_task cancelByProducingResumeData:^(NSData *resumeData) {
        if (completionHandler) WKLater(^{ completionHandler(resumeData); });
    }];
}

- (void)failWithError:(NSError *)error {
    if ([self.delegate respondsToSelector:@selector(download:didFailWithError:resumeData:)]) {
        [self.delegate download:self didFailWithError:error resumeData:error.userInfo[NSURLSessionDownloadTaskResumeData]];
    }
}
/// Where the file goes is only asked when it is there. A file that is already in that place stays, and the download fails.
- (void)URLSession:(NSURLSession *)session downloadTask:(NSURLSessionDownloadTask *)task didFinishDownloadingToURL:(NSURL *)location {
    // The file is gone when this returns.
    NSURL *kept = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:NSUUID.UUID.UUIDString]];
    NSError *error = nil;
    if (![NSFileManager.defaultManager moveItemAtURL:location toURL:kept error:&error]) return [self failWithError:error];
    [self.delegate download:self decideDestinationUsingResponse:task.response suggestedFilename:task.response.suggestedFilename ?: @"Unknown" completionHandler:^(NSURL *destination) {
        NSError *error = nil;
        if (!destination) {
            error = [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorCancelled userInfo:nil];
        } else {
            [NSFileManager.defaultManager moveItemAtURL:kept toURL:destination error:&error];
        }
        if (!error) {
            if ([self.delegate respondsToSelector:@selector(downloadDidFinish:)]) [self.delegate downloadDidFinish:self];
            return;
        }
        [NSFileManager.defaultManager removeItemAtURL:kept error:NULL];
        [self failWithError:error];
    }];
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
    [session finishTasksAndInvalidate];
    if (error) [self failWithError:error];
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task willPerformHTTPRedirection:(NSHTTPURLResponse *)response newRequest:(NSURLRequest *)request
    completionHandler:(void (^)(NSURLRequest *))completionHandler {
    if (![self.delegate respondsToSelector:@selector(download:willPerformHTTPRedirection:newRequest:decisionHandler:)]) return completionHandler(request);
    [self.delegate download:self willPerformHTTPRedirection:response newRequest:request decisionHandler:^(WKDownloadRedirectPolicy policy) {
        if (policy == WKDownloadRedirectPolicyCancel) [task cancel];
        completionHandler(policy == WKDownloadRedirectPolicyAllow ? request : nil);
    }];
}
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
    completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential *))completionHandler {
    if (![self.delegate respondsToSelector:@selector(download:didReceiveAuthenticationChallenge:completionHandler:)]) {
        return completionHandler(NSURLSessionAuthChallengePerformDefaultHandling, nil);
    }
    [self.delegate download:self didReceiveAuthenticationChallenge:challenge completionHandler:completionHandler];
}

@end
