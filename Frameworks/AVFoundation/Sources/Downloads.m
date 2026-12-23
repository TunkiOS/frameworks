#import <AVFoundation/AVFoundation.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// Nothing downloads media to play later. An app can still make the session as it starts, and gets no tasks from it. As Foundation's own
/// sessions are of classes that it doesn't name, this one hands on what isn't its own to one of them.
@implementation AVAssetDownloadURLSession {
    NSURLSession *_session;
}

+ (AVAssetDownloadURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)configuration assetDownloadDelegate:(id<AVAssetDownloadDelegate>)delegate
                                          delegateQueue:(NSOperationQueue *)delegateQueue {
    return [[self alloc] initWithSession:[NSURLSession sessionWithConfiguration:configuration delegate:delegate delegateQueue:delegateQueue]];
}
- (instancetype)initWithSession:(NSURLSession *)session {
    if ((self = [super init])) _session = session;
    return self;
}

- (NSURLSessionConfiguration *)configuration { return _session.configuration; }
- (id<NSURLSessionDelegate>)delegate { return _session.delegate; }
- (NSOperationQueue *)delegateQueue { return _session.delegateQueue; }
- (NSString *)sessionDescription { return _session.sessionDescription; }
- (void)setSessionDescription:(NSString *)description { _session.sessionDescription = description; }
- (void)finishTasksAndInvalidate { [_session finishTasksAndInvalidate]; }
- (void)invalidateAndCancel { [_session invalidateAndCancel]; }
- (void)resetWithCompletionHandler:(void (^)(void))completionHandler { [_session resetWithCompletionHandler:completionHandler]; }
- (void)flushWithCompletionHandler:(void (^)(void))completionHandler { [_session flushWithCompletionHandler:completionHandler]; }
- (void)getAllTasksWithCompletionHandler:(void (^)(NSArray<NSURLSessionTask *> *))completionHandler { [_session getAllTasksWithCompletionHandler:completionHandler]; }
- (void)getTasksWithCompletionHandler:(void (^)(NSArray<NSURLSessionDataTask *> *, NSArray<NSURLSessionUploadTask *> *, NSArray<NSURLSessionDownloadTask *> *))completionHandler {
    [_session getTasksWithCompletionHandler:completionHandler];
}

- (AVAssetDownloadTask *)assetDownloadTaskWithURLAsset:(AVURLAsset *)URLAsset assetTitle:(NSString *)title assetArtworkData:(NSData *)artworkData
                                               options:(NSDictionary<NSString *, id> *)options { return nil; }
- (AVAggregateAssetDownloadTask *)aggregateAssetDownloadTaskWithURLAsset:(AVURLAsset *)URLAsset mediaSelections:(NSArray<AVMediaSelection *> *)mediaSelections
                                                              assetTitle:(NSString *)title assetArtworkData:(NSData *)artworkData
                                                                 options:(NSDictionary<NSString *, id> *)options { return nil; }
#pragma clang diagnostic ignored "-Wnonnull"
- (AVAssetDownloadTask *)assetDownloadTaskWithConfiguration:(AVAssetDownloadConfiguration *)downloadConfiguration { return nil; }
#if TARGET_OS_IPHONE
- (AVAssetDownloadTask *)assetDownloadTaskWithURLAsset:(AVURLAsset *)URLAsset destinationURL:(NSURL *)destinationURL options:(NSDictionary<NSString *, id> *)options { return nil; }
#endif

@end
