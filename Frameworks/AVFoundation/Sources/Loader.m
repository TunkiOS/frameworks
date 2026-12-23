#import "Internal.h"

@interface AVAssetResourceLoadingRequest ()
- (instancetype)initWithURL:(NSURL *)url offset:(int64_t)offset length:(NSInteger)length wantsInformation:(BOOL)wantsInformation isFirst:(BOOL)isFirst;
/// Waits for the program to finish the request. The error of one that failed.
- (NSError *)wait;
- (void)cancel;
@end
@interface AVAssetResourceLoadingDataRequest ()
- (instancetype)initWithOffset:(int64_t)offset length:(NSInteger)length;
@property (readonly) NSMutableData *received;
@end

/// How much is asked for at once at least, as movies are read in small pieces.
static const NSInteger ChunkSize = 1 << 18;

@implementation AVAssetResourceLoader {
    __weak id<AVAssetResourceLoaderDelegate> _delegate;
    dispatch_queue_t _queue;
    NSMutableArray<AVAssetResourceLoadingRequest *> *_requests;
    BOOL _preloads, _sendsData;
}
+ (AVAssetResourceLoader *)made { return [[self alloc] initMade]; }
- (instancetype)initMade {
    if ((self = [super init])) _requests = [NSMutableArray array];
    return self;
}
- (void)setDelegate:(id<AVAssetResourceLoaderDelegate>)delegate queue:(dispatch_queue_t)delegateQueue {
    if (delegate && !delegateQueue) REFUSE("invalid parameter not satisfying: delegateQueue != nil");
    @synchronized (self) { _delegate = delegate, _queue = delegate ? delegateQueue : nil; }
}
- (id<AVAssetResourceLoaderDelegate>)delegate { @synchronized (self) { return _delegate; } }
- (dispatch_queue_t)delegateQueue { @synchronized (self) { return _queue; } }
- (BOOL)preloadsEligibleContentKeys { return _preloads; }
- (void)setPreloadsEligibleContentKeys:(BOOL)value { _preloads = value; }
- (BOOL)sendsCommonMediaClientDataAsHTTPHeaders { return _sendsData; }
- (void)setSendsCommonMediaClientDataAsHTTPHeaders:(BOOL)value { _sendsData = value; }

/// Hands a request to the delegate and waits until it is done with it.
- (NSError *)run:(AVAssetResourceLoadingRequest *)request {
    id<AVAssetResourceLoaderDelegate> delegate = self.delegate;
    dispatch_queue_t queue = self.delegateQueue;
    NSError *unanswered = AVFXError(AVErrorUnknown, -12894, nil);
    if (!delegate || !queue || ![delegate respondsToSelector:@selector(resourceLoader:shouldWaitForLoadingOfRequestedResource:)]) return unanswered;
    @synchronized (_requests) { [_requests addObject:request]; }
    dispatch_async(queue, ^{
        if (![delegate resourceLoader:self shouldWaitForLoadingOfRequestedResource:request]) [request finishLoadingWithError:unanswered];
    });
    NSError *error = [request wait];
    @synchronized (_requests) { [_requests removeObjectIdenticalTo:request]; }
    return error;
}
- (void)cancel {
    NSArray *requests;
    @synchronized (_requests) { requests = [_requests copy]; }
    id<AVAssetResourceLoaderDelegate> delegate = self.delegate;
    for (AVAssetResourceLoadingRequest *request in requests) {
        [request cancel];
        if ([delegate respondsToSelector:@selector(resourceLoader:didCancelLoadingRequest:)] && self.delegateQueue) {
            dispatch_async(self.delegateQueue, ^{ [delegate resourceLoader:self didCancelLoadingRequest:request]; });
        }
    }
}
- (AVFXLoader *)load:(NSURL **)location error:(NSError **)error {
    NSURL *url = *location;
    if (!self.delegate) return nil;
    AVAssetResourceLoadingRequest *first = [[AVAssetResourceLoadingRequest alloc] initWithURL:url offset:0 length:2 wantsInformation:YES isFirst:YES];
    if ((*error = [self run:first])) return nil;
    if (first.redirect.URL) {
        *location = first.redirect.URL;
        return nil;
    }
    __block int64_t start = 0;
    __block NSData *held = nil;
    int64_t size = first.contentInformationRequest.contentLength;
    return [AVFXLoader size:size read:^NSInteger(void *bytes, NSInteger count, int64_t offset) {
        // Several readers may ask at once.
        @synchronized (first) {
            if (!held || offset < start || offset >= start + (int64_t)held.length) {
                NSInteger wanted = MAX(count, ChunkSize);
                if (size > 0) wanted = (NSInteger)MIN((int64_t)wanted, size - offset);
                if (wanted <= 0) return 0;
                AVAssetResourceLoadingRequest *request = [[AVAssetResourceLoadingRequest alloc] initWithURL:url offset:offset length:wanted wantsInformation:NO isFirst:NO];
                if ([self run:request]) return -1;
                start = offset, held = [((AVAssetResourceLoadingDataRequest *)request.dataRequest).received copy];
            }
            NSInteger from = (NSInteger)(offset - start), given = MIN(count, (NSInteger)held.length - from);
            if (given <= 0) return 0;
            [held getBytes:bytes range:NSMakeRange(from, given)];
            return given;
        }
    }];
}
@end

@implementation AVAssetResourceLoadingRequest {
    NSURLRequest *_request;
    AVAssetResourceLoadingContentInformationRequest *_information;
    AVAssetResourceLoadingDataRequest *_data;
    NSURLResponse *_response;
    NSURLRequest *_redirect;
    NSError *_error;
    dispatch_semaphore_t _done;
    BOOL _isFinished, _isCancelled;
}
- (instancetype)initWithURL:(NSURL *)url offset:(int64_t)offset length:(NSInteger)length wantsInformation:(BOOL)wantsInformation isFirst:(BOOL)isFirst {
    if (!(self = [super init])) return nil;
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    [request setValue:[NSString stringWithFormat:@"bytes=%lld-%lld", offset, offset + length - 1] forHTTPHeaderField:@"Range"];
    _request = [request copy], _done = dispatch_semaphore_create(0);
    if (wantsInformation) _information = [AVAssetResourceLoadingContentInformationRequest made];
    _data = [[AVAssetResourceLoadingDataRequest alloc] initWithOffset:offset length:length];
    return self;
}
- (NSURLRequest *)request { return _request; }
- (BOOL)isFinished { @synchronized (self) { return _isFinished; } }
- (BOOL)isCancelled { @synchronized (self) { return _isCancelled; } }
- (AVAssetResourceLoadingContentInformationRequest *)contentInformationRequest { return _information; }
- (AVAssetResourceLoadingDataRequest *)dataRequest { return _data; }
- (AVAssetResourceLoadingRequestor *)requestor { return [AVAssetResourceLoadingRequestor made]; }
- (NSURLResponse *)response { return _response; }
- (void)setResponse:(NSURLResponse *)response { _response = [response copy]; }
- (NSURLRequest *)redirect { return _redirect; }
- (void)setRedirect:(NSURLRequest *)redirect { _redirect = [redirect copy]; }

- (NSError *)wait {
    dispatch_semaphore_wait(_done, DISPATCH_TIME_FOREVER);
    return _error;
}
- (void)end:(NSError *)error cancelled:(BOOL)isCancelled {
    @synchronized (self) {
        if (_isFinished || _isCancelled) return;
        _isCancelled = isCancelled, _isFinished = !isCancelled, _error = error;
    }
    dispatch_semaphore_signal(_done);
}
- (void)cancel { [self end:AVFXError(AVErrorOperationCancelled, 0, nil) cancelled:YES]; }
- (void)finishLoading { [self end:nil cancelled:NO]; }
- (void)finishLoadingWithError:(NSError *)error { [self end:error ?: AVFXError(AVErrorUnknown, 0, nil) cancelled:NO]; }
- (void)finishLoadingWithResponse:(NSURLResponse *)response data:(NSData *)data redirect:(NSURLRequest *)redirect {
    if (response) {
        self.response = response;
        _information.contentLength = response.expectedContentLength;
    }
    if (redirect) self.redirect = redirect;
    if (data) [_data respondWithData:data];
    [self finishLoading];
}
// Nothing here can make or read the keys of protected movies.
- (NSData *)streamingContentKeyRequestDataForApp:(NSData *)appIdentifier contentIdentifier:(NSData *)contentIdentifier options:(NSDictionary<NSString *, id> *)options error:(NSError **)outError {
    AVFXFail(outError, AVErrorContentIsProtected, 0);
    return nil;
}
- (NSData *)persistentContentKeyFromKeyVendorResponse:(NSData *)keyVendorResponse options:(NSDictionary<NSString *, id> *)options error:(NSError **)outError {
    AVFXFail(outError, AVErrorContentIsProtected, 0);
    return nil;
}
@end

@implementation AVAssetResourceLoadingRequestor
+ (AVAssetResourceLoadingRequestor *)made { return [[self alloc] initMade]; }
- (instancetype)initMade { return [super init]; }
- (BOOL)providesExpiredSessionReports { return NO; }
@end

@implementation AVAssetResourceLoadingContentInformationRequest {
    NSString *_contentType;
    long long _contentLength;
    BOOL _hasRanges, _isWhole;
    NSDate *_renewalDate;
}
+ (AVAssetResourceLoadingContentInformationRequest *)made { return [[self alloc] initMade]; }
- (instancetype)initMade { return [super init]; }
- (NSString *)contentType { return _contentType; }
- (void)setContentType:(NSString *)value { _contentType = [value copy]; }
- (NSArray<NSString *> *)allowedContentTypes { return AVURLAsset.audiovisualTypes; }
- (long long)contentLength { return _contentLength; }
- (void)setContentLength:(long long)value { _contentLength = value; }
- (BOOL)isByteRangeAccessSupported { return _hasRanges; }
- (void)setByteRangeAccessSupported:(BOOL)value { _hasRanges = value; }
- (NSDate *)renewalDate { return _renewalDate; }
- (void)setRenewalDate:(NSDate *)value { _renewalDate = [value copy]; }
- (BOOL)isEntireLengthAvailableOnDemand { return _isWhole; }
- (void)setEntireLengthAvailableOnDemand:(BOOL)value { _isWhole = value; }
@end

@implementation AVAssetResourceLoadingDataRequest {
    int64_t _offset;
    NSInteger _length;
}
- (instancetype)initWithOffset:(int64_t)offset length:(NSInteger)length {
    if ((self = [super init])) _offset = offset, _length = length, _received = [NSMutableData data];
    return self;
}
- (long long)requestedOffset { return _offset; }
- (NSInteger)requestedLength { return _length; }
- (BOOL)requestsAllDataToEndOfResource { return NO; }
- (long long)currentOffset { @synchronized (self) { return _offset + (long long)_received.length; } }
- (void)respondWithData:(NSData *)data { @synchronized (self) { [_received appendData:data]; } }
@end
