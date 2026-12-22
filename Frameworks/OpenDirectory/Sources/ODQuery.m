#import "Bridge.h"

// A search for records. The program can ask for the results, or have a delegate told of them on a run loop or an
// operation queue.

@implementation ODQuery {
    ODNode *_node;
    NSArray *_types, *_values, *_asked;
    NSString *_attribute;
    ODMatchType _match;
    NSInteger _limit;
    NSUUID *_identifier;
    __unsafe_unretained id<ODQueryDelegate> _delegate;
    NSOperationQueue *_queue;
    NSRunLoop *_loop;
    NSString *_mode;
    BOOL _isFinished;
    /// Counts the times the search was begun, so a delivery that was put off knows it is still the last one.
    NSUInteger _turn;
}

+ (ODQuery *)queryWithNode:(ODNode *)node
            forRecordTypes:(id)types
                 attribute:(ODAttributeType)attribute
                 matchType:(ODMatchType)match
               queryValues:(id)values
          returnAttributes:(id)asked
            maximumResults:(NSInteger)limit
                     error:(NSError **)error {
    return [[self alloc] initWithNode:node forRecordTypes:types attribute:attribute matchType:match queryValues:values
                     returnAttributes:asked maximumResults:limit error:error];
}

- (instancetype)initWithNode:(ODNode *)node
              forRecordTypes:(id)types
                   attribute:(ODAttributeType)attribute
                   matchType:(ODMatchType)match
                 queryValues:(id)values
            returnAttributes:(id)asked
              maximumResults:(NSInteger)limit
                       error:(NSError **)error {
    if (!node) {
        ODFail(error, kODErrorRecordParameterError);
        return nil;
    }
    if ((self = [super init])) {
        _node = node;
        _types = [ODStrings(types) copy];
        _attribute = [attribute copy];
        _match = match;
        _values = [ODStrings(values) copy];
        _asked = [ODStrings(asked) copy];
        _limit = limit;
        _identifier = [NSUUID UUID];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone { return self; }

- (NSString *)description {
    return [NSString stringWithFormat:@"<ODQuery %p [node: %@] [uuid: %@]>", self, _node.nodeName, _identifier.UUIDString];
}

/// The results, all at once. Once they were given there are no more, which is nil and no error.
- (NSArray *)resultsAllowingPartial:(BOOL)allowPartial error:(NSError **)error {
    @synchronized(self) {
        if (_isFinished) return nil;
        NSArray *entries = ODDirectoryFind(_types, _attribute, _match, _values, _limit);
        if (!entries) {
            ODFail(error, kODErrorRecordAttributeUnknownType);
            return nil;
        }
        _isFinished = YES;
        NSMutableArray *records = [NSMutableArray array];
        if (_node.hasRecords) {
            for (id entry in entries) [records addObject:[ODRecord recordWithEntry:entry asked:_asked]];
        }
        return records;
    }
}

/// Begins the search again.
- (void)synchronize {
    @synchronized(self) { _isFinished = NO; }
    [self deliver];
}

#pragma mark Telling the delegate

- (id<ODQueryDelegate>)delegate { return _delegate; }
- (void)setDelegate:(id<ODQueryDelegate>)delegate { _delegate = delegate; }

- (NSOperationQueue *)operationQueue { return _queue; }

- (void)setOperationQueue:(NSOperationQueue *)queue {
    _queue = queue;
    [self deliver];
}

- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSString *)mode {
    _loop = loop;
    _mode = [mode copy];
    [self deliver];
}

- (void)removeFromRunLoop:(NSRunLoop *)loop forMode:(NSString *)mode {
    if (loop != _loop) return;
    _loop = nil;
    @synchronized(self) { _turn++; }
}

- (void)deliver {
    NSUInteger turn;
    @synchronized(self) { turn = ++_turn; }
    void (^work)(void) = ^{ [self tellDelegateInTurn:turn]; };
    if (_queue) {
        [_queue addOperationWithBlock:work];
    } else if (_loop) {
        [_loop performInModes:@[ _mode ?: NSDefaultRunLoopMode ] block:work];
        CFRunLoopWakeUp(_loop.getCFRunLoop);
    }
}

/// Gives the delegate the results, then nil for the end.
- (void)tellDelegateInTurn:(NSUInteger)turn {
    @synchronized(self) {
        if (turn != _turn) return;
    }
    id<ODQueryDelegate> delegate = _delegate;
    if (!delegate) return;
    NSError *error = nil;
    NSArray *results = [self resultsAllowingPartial:NO error:&error];
    if (results.count > 0) [delegate query:self foundResults:results error:nil];
    [delegate query:self foundResults:nil error:error];
}

@end
