#import "Internal.h"

// Programs aren't to make metrics, but the loads do.
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// What a load fills in as it goes on.
@implementation NSURLSessionTaskTransactionMetrics
@synthesize request = _request, response = _response, fetchStartDate = _fetchStartDate, domainLookupStartDate = _domainLookupStartDate, domainLookupEndDate = _domainLookupEndDate,
    connectStartDate = _connectStartDate, secureConnectionStartDate = _secureConnectionStartDate, secureConnectionEndDate = _secureConnectionEndDate, connectEndDate = _connectEndDate,
    requestStartDate = _requestStartDate, requestEndDate = _requestEndDate, responseStartDate = _responseStartDate, responseEndDate = _responseEndDate, networkProtocolName = _networkProtocolName,
    reusedConnection = _reusedConnection, resourceFetchType = _resourceFetchType, countOfRequestHeaderBytesSent = _countOfRequestHeaderBytesSent,
    countOfRequestBodyBytesSent = _countOfRequestBodyBytesSent, countOfRequestBodyBytesBeforeEncoding = _countOfRequestBodyBytesBeforeEncoding,
    countOfResponseHeaderBytesReceived = _countOfResponseHeaderBytesReceived, countOfResponseBodyBytesReceived = _countOfResponseBodyBytesReceived,
    countOfResponseBodyBytesAfterDecoding = _countOfResponseBodyBytesAfterDecoding, localAddress = _localAddress, localPort = _localPort, remoteAddress = _remoteAddress, remotePort = _remotePort,
    negotiatedTLSProtocolVersion = _negotiatedTLSProtocolVersion, negotiatedTLSCipherSuite = _negotiatedTLSCipherSuite, cellular = _cellular, expensive = _expensive, constrained = _constrained;
- (instancetype)init { return [super init]; }
+ (instancetype)new { return [[self alloc] init]; }
+ (instancetype)cfn_metrics { return [[self alloc] init]; }
// Loads go straight to their servers, over one path, with names looked up by the system.
- (BOOL)isProxyConnection { return NO; }
- (BOOL)isMultipath { return NO; }
- (NSURLSessionTaskMetricsDomainResolutionProtocol)domainResolutionProtocol { return NSURLSessionTaskMetricsDomainResolutionProtocolUnknown; }
- (NSURLSessionTaskMetricsEarlyDataStatus)earlyDataStatus { return (NSURLSessionTaskMetricsEarlyDataStatus)0; }
@end

@implementation NSURLSessionTaskMetrics
@synthesize transactionMetrics = _transactionMetrics, taskInterval = _taskInterval, redirectCount = _redirectCount;
- (instancetype)init {
    if ((self = [super init])) {
        _transactionMetrics = @[];
        _taskInterval = [NSDateInterval new];
    }
    return self;
}
+ (instancetype)new { return [[self alloc] init]; }
+ (instancetype)cfn_metrics { return [[self alloc] init]; }
@end
