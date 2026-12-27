// What the files of CFNetwork share. The rules are in CFNetworkPrivate, which Bridge.swift calls.
#import <Foundation/Foundation.h>
#import <CFNetwork/CFNetwork.h>
#import <Security/Security.h>

#define HIDDEN __attribute__((visibility("hidden")))
/// For an initializer whose name doesn't start with init.
#define INITIALIZER __attribute__((objc_method_family(init)))

NS_ASSUME_NONNULL_BEGIN

// MARK: - CFNetworkPrivate

extern HIDDEN NSString *CFNCanonicalHeader(NSString *name);
extern HIDDEN NSString *CFNCanonicalMethod(NSString *method);
extern HIDDEN BOOL CFNIsIdempotent(NSString *method);
extern HIDDEN NSString *_Nullable CFNContentType(NSString *_Nullable field);
extern HIDDEN NSString *_Nullable CFNCharset(NSString *_Nullable field);
extern HIDDEN int64_t CFNContentLength(NSString *_Nullable field);
extern HIDDEN NSString *CFNSuggestedFilename(NSString *_Nullable disposition, NSURL *_Nullable url, NSString *_Nullable type);
extern HIDDEN NSString *_Nullable CFNTypeOfExtension(NSString *extension);
extern HIDDEN NSString *CFNSniffedType(NSData *body);
extern HIDDEN NSString *CFNStatusText(NSInteger status);
/// The type, the character set or NSNull, and the data.
extern HIDDEN NSArray *_Nullable CFNReadDataURL(NSString *url);
extern HIDDEN NSString *CFNFileKey(NSString *text);

/// Cookies pass as their properties.
extern HIDDEN NSDictionary *_Nullable CFNCookieProperties(NSDictionary *properties);
extern HIDDEN NSArray<NSDictionary *> *CFNParseCookies(NSString *field, NSURL *url);
extern HIDDEN id CFNJarMake(NSArray<NSDictionary *> *cookies);
extern HIDDEN NSArray<NSDictionary *> *CFNJarCookies(id jar);
extern HIDDEN NSArray<NSDictionary *> *CFNJarCookiesForURL(id jar, NSURL *url);
extern HIDDEN void CFNJarSet(id jar, NSDictionary *cookie);
extern HIDDEN void CFNJarSetForURL(id jar, NSArray<NSDictionary *> *cookies, NSURL *_Nullable url, NSURL *_Nullable main);
extern HIDDEN void CFNJarDelete(id jar, NSDictionary *cookie);
extern HIDDEN void CFNJarRemoveSince(id jar, NSDate *date);
extern HIDDEN NSInteger CFNJarPolicy(id jar);
extern HIDDEN void CFNJarSetPolicy(id jar, NSInteger policy);

/// The fields are pairs of a name and a value.
extern HIDDEN NSData *CFNRequestHead(NSString *method, NSURL *url, NSArray<NSArray<NSString *> *> *fields);
extern HIDDEN NSString *CFNHostField(NSURL *url);
extern HIDDEN NSData *CFNChunk(NSData *_Nullable data);

typedef NS_ENUM(NSInteger, CFNReadEvent) { CFNReadInformational, CFNReadHead, CFNReadData, CFNReadEnd };
extern HIDDEN id CFNReaderMake(NSString *method);
/// The events in what was read, each an array of a CFNReadEvent and its object; nil and an NSURLError code when it can't be read. No
/// data means that the connection closed.
extern HIDDEN NSArray<NSArray *> *_Nullable CFNReaderRead(id reader, NSData *_Nullable data, NSInteger *code);
extern HIDDEN BOOL CFNReaderHasStarted(id reader);

extern HIDDEN NSURL *_Nullable CFNRedirectURL(NSString *location, NSURL *url);
extern HIDDEN NSString *CFNRedirectMethod(NSInteger status, NSString *method);
extern HIDDEN BOOL CFNIsRedirect(NSInteger status);
extern HIDDEN NSInteger CFNRedirectLimit(void);
extern HIDDEN NSString *CFNOrigin(NSURL *url);

typedef NS_ENUM(NSInteger, CFNCacheDecision) { CFNCacheUse, CFNCacheRevalidate, CFNCacheLoad, CFNCacheFail };
extern HIDDEN CFNCacheDecision CFNDecideCache(NSInteger policy, NSDictionary *_Nullable request, NSInteger status, NSDictionary *_Nullable stored, NSDictionary *_Nullable storedRequest, NSDate *_Nullable received, NSDictionary *_Nullable __strong *_Nonnull conditions);
extern HIDDEN BOOL CFNCacheOffers(NSString *method, NSInteger status, NSDictionary *_Nullable request, NSDictionary *_Nullable response, BOOL forStoring);
extern HIDDEN NSDictionary *CFNCacheUpdate(NSDictionary *stored, NSDictionary *_Nullable response);
extern HIDDEN id CFNStoreMake(NSInteger capacity);
extern HIDDEN void CFNStoreSet(id store, id value, NSInteger cost, NSString *key);
extern HIDDEN id _Nullable CFNStoreGet(id store, NSString *key);
extern HIDDEN void CFNStoreRemove(id store, NSString *_Nullable key);
extern HIDDEN void CFNStoreRemoveWhere(id store, BOOL (^condition)(id value));
extern HIDDEN NSInteger CFNStoreCost(id store);
extern HIDDEN void CFNStoreSetCapacity(id store, NSInteger capacity);

/// Each challenge is a dictionary with `digest`, `stale`, `realm` and `parameters`.
extern HIDDEN NSArray<NSDictionary *> *CFNParseChallenges(NSString *field);
extern HIDDEN NSString *CFNAnswerChallenge(NSDictionary *challenge, NSString *user, NSString *password, NSString *method, NSURL *url, NSInteger count);

typedef NS_ENUM(NSInteger, CFNSocketEvent) { CFNSocketText = 1, CFNSocketBinary = 2, CFNSocketClose = 8, CFNSocketPing = 9, CFNSocketPong = 10 };
extern HIDDEN NSString *CFNSocketKey(void);
extern HIDDEN BOOL CFNSocketAccepts(NSInteger status, NSDictionary *headers, NSString *key);
extern HIDDEN NSData *CFNSocketFrame(CFNSocketEvent kind, NSData *payload);
extern HIDDEN NSData *CFNSocketClosePayload(NSInteger code, NSData *_Nullable reason);
extern HIDDEN id CFNSocketReaderMake(NSInteger limit);
/// The events in what was read, each an array of a CFNSocketEvent, its object, and a close's code; nil and the code to close with when
/// the server breaks the rules.
extern HIDDEN NSArray<NSArray *> *_Nullable CFNSocketRead(id reader, NSData *data, NSInteger limit, NSInteger *code);

// MARK: - Shared by the classes

/// Every load runs on this queue, one step at a time.
extern HIDDEN dispatch_queue_t CFNQueue(void);
extern HIDDEN NSError *CFNError(NSInteger code, NSURL *_Nullable url, NSError *_Nullable underlying);
extern HIDDEN NSError *CFNCause(NSError *error);
extern HIDDEN NSError *CFNPOSIXError(int code, NSURL *_Nullable url);
extern HIDDEN NSString *CFNUserAgent(void);
/// What this process keeps files under: its bundle identifier, else its name.
extern HIDDEN NSString *CFNProcessIdentifier(void);

@interface NSURLRequest ()
@property (readonly) NSMutableDictionary<NSString *, id> *cfn_properties;
/// Takes a body stream once: a second load needs another one.
- (nullable NSInputStream *)cfn_bodyStream;
@end

@interface NSURLResponse ()
- (void)cfn_setMIMEType:(nullable NSString *)type;
- (void)cfn_setLength:(int64_t)length;
@end

@interface NSCachedURLResponse ()
/// The fields of the request it answered, and when.
@property (copy, nullable) NSDictionary *cfn_requestFields;
@property (strong, nullable) NSDate *cfn_date;
@end

@interface NSHTTPCookie ()
- (instancetype)cfn_initWithDictionary:(NSDictionary *)dictionary INITIALIZER;
@end

@interface NSHTTPCookieStorage ()
+ (instancetype)cfn_ephemeralStorage;
- (instancetype)cfn_initWithFile:(NSURL *)file INITIALIZER;
@end

@interface NSURLCredentialStorage ()
+ (instancetype)cfn_ephemeralStorage;
- (void)cfn_removeAll;
@end

@interface NSURLProtectionSpace ()
- (instancetype)cfn_initWithHost:(NSString *)host port:(NSInteger)port protocol:(NSString *)protocol method:(NSString *)method trust:(nullable SecTrustRef)trust names:(nullable NSArray<NSData *> *)names INITIALIZER;
@end

/// Takes the answer to a challenge once, from whoever has its sender.
HIDDEN @interface CFNChallengeSender : NSObject <NSURLAuthenticationChallengeSender>
- (instancetype)initWithHandler:(void (^)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *_Nullable credential))handler;
@end

// MARK: - Loading

/// What the loads of a session share: its settings, its connections, and the passwords that worked.
HIDDEN @interface CFNContext : NSObject
@property (strong, readonly) NSURLSessionConfiguration *configuration;
/// Whether the classes given to +[NSURLProtocol registerClass:] are asked before the configuration's.
@property BOOL usesRegisteredClasses;
- (instancetype)initWithConfiguration:(NSURLSessionConfiguration *)configuration;
/// The one that NSURLConnection uses.
+ (CFNContext *)sharedContext;
/// Closes the connections that nothing uses.
- (void)closeConnections;
@end

/// A connection to a server, over Network's. Everything is called on CFNQueue, and calls back on it.
HIDDEN @interface CFNTransport : NSObject
- (instancetype)initWithHost:(NSString *)host port:(NSInteger)port isSecure:(BOOL)isSecure request:(nullable NSURLRequest *)request context:(CFNContext *)context;
/// Asked whether to trust the server, and for a certificate of the client's. Without them the system decides, and there is none.
@property (copy, nullable) void (^trustHandler)(SecTrustRef trust, void (^answer)(BOOL isTrusted));
@property (copy, nullable) void (^identityHandler)(NSArray<NSData *> *names, void (^answer)(NSURLCredential *_Nullable credential));
@property (copy, nullable) void (^waitingHandler)(void);
/// Set by whoever refuses the server, to fail with this instead of a TLS error.
@property (strong, nullable) NSError *refusal;
- (void)openWithHandler:(void (^)(NSError *_Nullable error))handler;
- (void)send:(nullable NSData *)data isLast:(BOOL)isLast handler:(void (^)(NSError *_Nullable error))handler;
/// Reads what there is, at least a byte. The data is nil at the end.
- (void)receiveWithHandler:(nullable void (^)(NSData *_Nullable data, NSError *_Nullable error))handler;
- (void)close;
@property (readonly) BOOL isClosed;
/// How many requests it has had.
@property NSInteger uses;
@property (strong, readonly, nullable) NSDate *started, *resolved, *connected, *ready;
@property (copy, readonly, nullable) NSString *localAddress, *remoteAddress;
@property (copy, readonly, nullable) NSNumber *localPort, *remotePort, *tlsVersion, *tlsCipher;
@property (readonly) BOOL isExpensive, isConstrained, isCellular;
@end

/// Hands out connections, no more to a server at once than the configuration says.
@interface CFNContext ()
/// Gives an idle connection to the server or none, which means that a new one may be made. The result cancels the wait.
- (dispatch_block_t)takeConnectionTo:(NSString *)origin isFresh:(BOOL)isFresh handler:(void (^)(CFNTransport *_Nullable idle))handler;
/// Ends a turn. The connection is kept for the next one, if there is one to keep.
- (void)endTurn:(NSString *)origin keeping:(nullable CFNTransport *)transport;
/// The Authorization for a URL, if a password worked for its folder.
- (nullable NSString *)authorizationForURL:(NSURL *)url method:(NSString *)method;
- (void)rememberChallenge:(NSDictionary *)challenge credential:(NSURLCredential *)credential forURL:(NSURL *)url;
- (void)forgetPasswords;
@end

@class CFNLoad;

/// Who a load is for: a task or an NSURLConnection. It is told on CFNQueue; answers may come on any.
@protocol CFNLoadOwner <NSObject>
/// The request it now makes: the first, one filled in by its protocol, or a redirect's.
- (void)load:(CFNLoad *)load didChangeRequest:(NSURLRequest *)request;
- (void)load:(CFNLoad *)load willRedirect:(NSURLResponse *)response toRequest:(NSURLRequest *)request answer:(void (^)(NSURLRequest *_Nullable request))answer;
- (void)load:(CFNLoad *)load didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)load:(CFNLoad *)load didReceiveResponse:(NSURLResponse *)response answer:(void (^)(NSURLSessionResponseDisposition disposition))answer;
- (void)load:(CFNLoad *)load didReceiveData:(NSData *)data;
- (void)load:(CFNLoad *)load willCache:(NSCachedURLResponse *)response answer:(void (^)(NSCachedURLResponse *_Nullable response))answer;
- (void)load:(CFNLoad *)load didSend:(int64_t)count total:(int64_t)total expected:(int64_t)expected;
- (void)load:(CFNLoad *)load needsBody:(void (^)(NSInputStream *_Nullable stream))answer;
- (void)load:(CFNLoad *)load didReceiveInformational:(NSHTTPURLResponse *)response;
- (void)loadIsWaiting:(CFNLoad *)load;
- (void)load:(CFNLoad *)load didFinishWithError:(nullable NSError *)error;
@end

/// One load, from its request to its end: it picks a protocol, follows redirects, and tells its owner in order. It is the client of the
/// protocols. It keeps itself while it runs.
HIDDEN @interface CFNLoad : NSObject <NSURLProtocolClient>
- (instancetype)initWithRequest:(NSURLRequest *)request context:(CFNContext *)context task:(nullable NSURLSessionTask *)task owner:(id<CFNLoadOwner>)owner;
@property (strong, readonly) CFNContext *context;
@property (strong, nullable) id<CFNLoadOwner> owner;
@property (strong, readonly) NSURLRequest *request;
@property (strong, readonly) NSMutableArray<NSURLSessionTaskTransactionMetrics *> *transactions;
@property (readonly) NSInteger redirects;
/// The error of a load whose challenge was cancelled.
@property NSInteger cancelledChallengeCode;
- (void)start;
- (void)cancelWithError:(NSError *)error;
/// Holds back what the owner is told.
@property (nonatomic) BOOL isSuspended;
/// Whether it waits for its owner, and not for the network.
@property (readonly) BOOL isHeld;

// For the protocols here.
/// Runs a block after everything the owner has been told so far, and its answers.
- (void)whenReady:(dispatch_block_t)block;
- (void)didSend:(int64_t)count total:(int64_t)total expected:(int64_t)expected;
- (void)needsBody:(void (^)(NSInputStream *_Nullable stream))answer;
- (void)didReceiveInformational:(NSHTTPURLResponse *)response;
- (void)isWaiting;
/// The response came from the cache, so it isn't stored again.
@property BOOL isFromCache;
@end

/// What the protocols here do beyond NSURLProtocol's methods. They run on CFNQueue; those of programs have a thread with a run loop.
HIDDEN @interface CFNProtocol : NSURLProtocol
/// The owner didn't want to follow the redirect: gives it the response itself.
- (void)refuseRedirect;
@end
HIDDEN @interface CFNHTTPProtocol : CFNProtocol
@end
HIDDEN @interface CFNDataProtocol : CFNProtocol
@end
HIDDEN @interface CFNFileProtocol : CFNProtocol
@end
HIDDEN @interface CFNAboutProtocol : CFNProtocol
@end
extern HIDDEN NSArray<Class> *CFNBuiltInClasses(void);
extern HIDDEN NSArray<Class> *CFNRegisteredClasses(void);

/// Asks whether to trust a server, as a challenge for a load or for a task without one.
extern HIDDEN void CFNEvaluateTrust(SecTrustRef trust, void (^answer)(NSError *_Nullable error));
extern HIDDEN NSError *CFNTrustError(NSError *_Nullable cause, NSURL *url, SecTrustRef trust);

typedef void (^CFNChallengeAnswer)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *_Nullable credential);
/// Has a connection ask about the server's certificate, and for one of the client's. A cancelled challenge fails it with the code.
extern HIDDEN void CFNSetChallenges(CFNTransport *transport, NSURL *url, NSInteger port, NSInteger cancelledCode, void (^ask)(NSURLProtectionSpace *space, CFNChallengeAnswer answer));
/// The port of a URL, or its scheme's.
extern HIDDEN NSInteger CFNPort(NSURL *url);

// MARK: - Tasks

@interface NSURLSession ()
- (instancetype)cfn_initWithConfiguration:(NSURLSessionConfiguration *)configuration delegate:(nullable id<NSURLSessionDelegate>)delegate queue:(nullable NSOperationQueue *)queue INITIALIZER;
@property (strong, readonly) CFNContext *cfn_context;
/// Runs a block on the delegate's queue.
- (void)cfn_perform:(dispatch_block_t)block;
- (void)cfn_taskEnded:(NSURLSessionTask *)task;
/// Has another task take the place, and the number, of one.
- (void)cfn_replace:(NSURLSessionTask *)task with:(NSURLSessionTask *)other;
@end

@interface NSURLSessionTask () <CFNLoadOwner>
- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier request:(nullable NSURLRequest *)request INITIALIZER;
@property (strong, readonly) NSURLSession *cfn_session;
@property (copy, readwrite, nullable) NSURLRequest *currentRequest;
@property (copy, readwrite, nullable) NSURLResponse *response;
@property (copy, readwrite, nullable) NSError *error;
@property (readwrite) NSURLSessionTaskState state;
@property (readwrite) int64_t countOfBytesSent, countOfBytesReceived, countOfBytesExpectedToSend, countOfBytesExpectedToReceive;
@property (strong, nullable) CFNLoad *cfn_load;
@property (readonly) BOOL cfn_isFinished;

// For the kinds of tasks. All are called on CFNQueue.
/// Starts the work, once.
- (void)cfn_begin;
- (void)cfn_startLoad:(NSURLRequest *)request;
- (void)cfn_suspensionChanged:(BOOL)isSuspended;
/// Ends the work at the program's wish or the clock's.
- (void)cfn_stopWithError:(NSError *)error;
/// Tells the delegate that the task is over. The block runs after the metrics, before the end.
- (void)cfn_finishWithError:(nullable NSError *)error telling:(nullable dispatch_block_t)last;
/// Tells the program the end, on the delegate's queue. Not called after a completion handler took it.
- (void)cfn_completeWithError:(nullable NSError *)error;
/// The metrics' transactions.
- (NSArray<NSURLSessionTaskTransactionMetrics *> *)cfn_transactions;
/// Tells the delegate what the task did so far; only the first call does anything.
- (void)cfn_tellMetrics;
- (void)cfn_took:(NSURLResponse *)response;
- (void)cfn_count:(int64_t)length;
/// Gives so much data to the delegate, holding the work back when it falls behind.
- (void)cfn_deliver:(NSUInteger)length with:(dispatch_block_t)block;
/// The task's own delegate if it has the method, else the session's if it does.
- (nullable id)cfn_receiver:(SEL)selector;
- (void)cfn_challenge:(NSURLAuthenticationChallenge *)challenge answer:(CFNChallengeAnswer)answer;
@end

@interface NSURLSessionDataTask ()
@property (copy, nullable) void (^cfn_handler)(NSData *_Nullable data, NSURLResponse *_Nullable response, NSError *_Nullable error);
@end
@interface NSURLSessionUploadTask ()
@property (copy, nullable) NSData *cfn_body;
@property (copy, nullable) NSURL *cfn_file;
/// The body comes from the delegate.
@property BOOL cfn_isStreamed;
@end
@interface NSURLSessionDownloadTask ()
@property (copy, nullable) void (^cfn_handler)(NSURL *_Nullable location, NSURLResponse *_Nullable response, NSError *_Nullable error);
- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier resumeData:(NSData *)data INITIALIZER;
/// Goes on with the load of a data task.
- (void)cfn_takeOver:(NSURLSessionDataTask *)task;
@end
@interface NSURLSessionStreamTask ()
- (instancetype)cfn_initWithSession:(NSURLSession *)session identifier:(NSUInteger)identifier host:(NSString *)host port:(NSInteger)port INITIALIZER;
@end
@interface NSURLSessionWebSocketTask ()
+ (NSURLRequest *)cfn_requestFor:(NSURLRequest *)request protocols:(nullable NSArray<NSString *> *)protocols;
@end

// The parts of metrics are filled in as a load goes on.
@interface NSURLSessionTaskTransactionMetrics ()
+ (instancetype)cfn_metrics;
@property (copy, readwrite) NSURLRequest *request;
@property (copy, readwrite, nullable) NSURLResponse *response;
@property (copy, readwrite, nullable) NSDate *fetchStartDate, *domainLookupStartDate, *domainLookupEndDate, *connectStartDate, *secureConnectionStartDate, *secureConnectionEndDate,
    *connectEndDate, *requestStartDate, *requestEndDate, *responseStartDate, *responseEndDate;
@property (copy, readwrite, nullable) NSString *networkProtocolName, *localAddress, *remoteAddress;
@property (copy, readwrite, nullable) NSNumber *localPort, *remotePort, *negotiatedTLSProtocolVersion, *negotiatedTLSCipherSuite;
@property (readwrite, getter=isReusedConnection) BOOL reusedConnection;
@property (readwrite, getter=isCellular) BOOL cellular;
@property (readwrite, getter=isExpensive) BOOL expensive;
@property (readwrite, getter=isConstrained) BOOL constrained;
@property (readwrite) NSURLSessionTaskMetricsResourceFetchType resourceFetchType;
@property (readwrite) int64_t countOfRequestHeaderBytesSent, countOfRequestBodyBytesSent, countOfRequestBodyBytesBeforeEncoding, countOfResponseHeaderBytesReceived,
    countOfResponseBodyBytesReceived, countOfResponseBodyBytesAfterDecoding;
@end
@interface NSURLSessionTaskMetrics ()
+ (instancetype)cfn_metrics;
@property (copy, readwrite) NSArray<NSURLSessionTaskTransactionMetrics *> *transactionMetrics;
@property (copy, readwrite) NSDateInterval *taskInterval;
@property (readwrite) NSUInteger redirectCount;
@end

// MARK: - Bonjour

/// The TXT record of a dictionary of data, strings and NSNull; nil when it can't be written.
extern HIDDEN NSData *_Nullable CFNServiceText(NSDictionary *entries);
/// The data of each key in a TXT record, or NSNull; nil when there is no record.
extern HIDDEN NSDictionary *_Nullable CFNServiceEntries(NSData *record);
/// The NSNetServicesError for an error of the daemon.
extern HIDDEN NSInteger CFNServiceErrorCode(NSInteger error);
/// What a search has found so far.
extern HIDDEN id CFNTallyMake(void);
/// Notes a name, type and domain. The changes to tell are arrays of those three, whether it was found, and whether more follow.
extern HIDDEN NSArray<NSArray *> *CFNTallyNote(id tally, NSArray<NSString *> *item, BOOL isFound, NSInteger interface, BOOL hasMore);

/// A pair of streams to a host that isn't known yet. They connect when the block has found it, and end when it finds nil.
extern HIDDEN void CFNMakeLateStreams(NSInputStream *_Nullable __strong *_Nonnull input, NSOutputStream *_Nullable __strong *_Nonnull output, void (^find)(void (^found)(NSString *_Nullable host, NSInteger port)));

NS_ASSUME_NONNULL_END
