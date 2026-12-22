#import <CallKit/CallKit.h>

// What the classes share, and the functions of Bridge.swift.

#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#if !TARGET_OS_OSX

#define HIDDEN __attribute__((visibility("hidden")))

/// What an action asks of a call.
typedef NS_ENUM(NSInteger, CXRequest) { CXRequestOther, CXRequestStart, CXRequestAnswer, CXRequestEnd, CXRequestHold, CXRequestUnhold, CXRequestGroup };

/// The one queue on which calls change, and the functions below are called.
extern HIDDEN dispatch_queue_t CXServiceQueue(void);

/// Begins the requests of a transaction, with the calls they are of. It is a code of CXErrorDomainRequestTransaction, or -1
/// if they can be done. Each of `others` is the call to group with, or NSNull.
extern HIDDEN NSInteger CXBeginRequests(NSArray<NSUUID *> *calls, NSArray<NSNumber *> *requests, NSArray *others, NSUInteger maximumGroups);

// What happens to a call. The changes that observers see are told to them.

extern HIDDEN void CXFinishRequest(NSUUID *call, CXRequest request, NSUUID *other, BOOL isFulfilled);
extern HIDDEN void CXCallConnected(NSUUID *call);
extern HIDDEN void CXCallEnded(NSUUID *call);
/// Ends every call.
extern HIDDEN void CXEndCalls(void);
/// Whether a call hasn't ended.
extern HIDDEN BOOL CXHasCalls(void);

/// Bits of a call's state, as Bridge.swift gives them.
typedef NS_OPTIONS(NSInteger, CXState) { CXStateOutgoing = 1, CXStateOnHold = 2, CXStateConnected = 4, CXStateEnded = 8 };
/// Calls a block with each call that hasn't ended.
extern HIDDEN void CXEachCall(void (^block)(NSUUID *call, CXState state));
/// Tells every observer about a call. It is what Bridge.swift calls.
extern HIDDEN void CXCallChanged(NSUUID *call, CXState state);

/// A code of CXErrorDomainCallDirectoryManager for a number that can't follow the last one of `entries`, or 0. `entries`
/// begins as NULL, and is what CXNewEntries makes.
extern HIDDEN id CXNewEntries(void) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger CXAddEntry(id entries, int64_t number);

@interface CXAction (Internal)
@property (readonly) CXRequest request;
/// The call to group with.
@property (readonly) NSUUID *otherCall;
/// The provider's delegate method for this kind of action, or NULL.
@property (readonly) SEL performer;
/// Gives the action to a provider: `finished` is called once when it is fulfilled or fails.
- (void)handOverWithTimeout:(NSTimeInterval)timeout finished:(void (^)(CXAction *action, BOOL isFulfilled))finished;
@end

/// Does a transaction with the program's provider, and answers with an error or nil.
extern HIDDEN void CXRequestTransaction(CXTransaction *transaction, void (^done)(NSError *error));

#endif
