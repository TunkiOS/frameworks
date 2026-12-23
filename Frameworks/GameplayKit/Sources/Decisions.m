#import "Internal.h"

#pragma mark Decision trees

typedef NS_ENUM(NSInteger, GKBranchKind) { GKBranchValue, GKBranchPredicate, GKBranchWeight };

@interface GKDecisionNode () <NSSecureCoding> {
@package
    id<NSObject> _attribute;
    // How it is reached: a value, a predicate or a weight.
    GKBranchKind _kind;
    id _condition;
    NSMutableArray<GKDecisionNode *> *_branches;
    NSInteger _depth, _examples;
}
@end

@implementation GKDecisionNode

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    if ((self = [super init])) {
        _branches = [NSMutableArray new];
        _depth = 1;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSSet *classes = [NSSet setWithObjects:NSArray.class, NSString.class, NSNumber.class, NSDate.class, NSData.class, NSURL.class, NSPredicate.class, GKDecisionNode.class, nil];
    _attribute = coder.requiresSecureCoding ? [coder decodeObjectOfClasses:classes forKey:@"attribute"] : [coder decodeObjectForKey:@"attribute"];
    _condition = coder.requiresSecureCoding ? [coder decodeObjectOfClasses:classes forKey:@"condition"] : [coder decodeObjectForKey:@"condition"];
    if ([_condition isKindOfClass:NSPredicate.class]) [_condition allowEvaluation];
    _kind = [coder decodeIntegerForKey:@"kind"];
    _depth = [coder decodeIntegerForKey:@"depth"];
    _examples = [coder decodeIntegerForKey:@"examples"];
    [_branches setArray:[coder decodeObjectOfClasses:classes forKey:@"branches"] ?: @[]];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_attribute forKey:@"attribute"];
    [coder encodeObject:_condition forKey:@"condition"];
    [coder encodeInteger:_kind forKey:@"kind"];
    [coder encodeInteger:_depth forKey:@"depth"];
    [coder encodeInteger:_examples forKey:@"examples"];
    [coder encodeObject:_branches forKey:@"branches"];
}

- (instancetype)_branchOfKind:(GKBranchKind)kind condition:(id)condition attribute:(id<NSObject>)attribute {
    GKDecisionNode *branch = [self.class new];
    branch->_kind = kind;
    branch->_condition = condition;
    branch->_attribute = attribute;
    [_branches addObject:branch];
    return branch;
}
- (instancetype)createBranchWithValue:(NSNumber *)value attribute:(id<NSObject>)attribute {
    return [self _branchOfKind:GKBranchValue condition:value attribute:attribute];
}
- (instancetype)createBranchWithPredicate:(NSPredicate *)predicate attribute:(id<NSObject>)attribute {
    return [self _branchOfKind:GKBranchPredicate condition:predicate attribute:attribute];
}
- (instancetype)createBranchWithWeight:(NSInteger)weight attribute:(id<NSObject>)attribute {
    return [self _branchOfKind:GKBranchWeight condition:@(weight) attribute:attribute];
}

/// The branch that an answer leads to, or one at random if they have weights.
- (GKDecisionNode *)_branchForAnswer:(id)answer source:(id<GKRandom>)source {
    NSUInteger total = 0;
    for (GKDecisionNode *branch in _branches) {
        if (branch->_kind == GKBranchWeight) total += MAX(0, [branch->_condition integerValue]);
        else if (answer && (branch->_kind == GKBranchValue ? [branch->_condition isEqual:answer] : [branch->_condition evaluateWithObject:answer])) return branch;
    }
    if (!total) return nil;
    NSInteger left = [source nextIntWithUpperBound:total];
    for (GKDecisionNode *branch in _branches) {
        if (branch->_kind != GKBranchWeight) continue;
        left -= MAX(0, [branch->_condition integerValue]);
        if (left < 0) return branch;
    }
    return nil;
}

- (void)_describeAt:(NSUInteger)level in:(NSMutableString *)text {
    [text appendString:[@"" stringByPaddingToLength:level withString:@"\t" startingAtIndex:0]];
    if (_condition) [text appendFormat:@"%@, ", _condition];
    [text appendFormat:@"%@(depth:%ld, ex:%ld)\n", _attribute, (long)_depth, (long)_examples];
    for (GKDecisionNode *branch in _branches) [branch _describeAt:level + 1 in:text];
}

@end

@implementation GKDecisionTree

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithAttribute:(id<NSObject>)attribute {
    if ((self = [super init])) {
        _rootNode = [GKDecisionNode new];
        _rootNode->_attribute = attribute;
    }
    return self;
}

/// The number of an object among others, where it is put if it is not there.
static NSInteger Number(NSMutableArray *objects, id object) {
    NSUInteger index = [objects indexOfObject:object];
    if (index != NSNotFound) return index;
    [objects addObject:object];
    return objects.count - 1;
}
static void Fill(GKDecisionNode *node, NSArray *learned, NSArray *attributes, NSArray *answers, NSArray *actions, NSInteger depth) {
    node->_depth = depth;
    node->_examples = [learned[1] integerValue];
    NSInteger number = [learned[0] integerValue];
    if (learned.count == 2) {
        node->_attribute = actions[number];
        return;
    }
    node->_attribute = attributes[number];
    id answer = answers[[learned[2] integerValue]];
    Fill([node createBranchWithValue:answer attribute:@""], learned[3], attributes, answers, actions, depth + 1);
    Fill([node createBranchWithPredicate:[NSPredicate predicateWithFormat:@"SELF != %@", answer] attribute:@""], learned[4], attributes, answers, actions, depth + 1);
}
- (instancetype)initWithExamples:(NSArray<NSArray *> *)examples actions:(NSArray *)actions attributes:(NSArray *)attributes {
    if (!(self = [super init])) return nil;
    NSUInteger questions = attributes.count;
    BOOL isComplete = examples.count == actions.count && examples.count;
    for (NSArray *example in examples) isComplete = isComplete && example.count == questions;
    if (!isComplete) {
        NSLog(@"GKDecisionTree: %lu examples of %lu attributes do not go with %lu actions", (unsigned long)examples.count, (unsigned long)questions, (unsigned long)actions.count);
        return self;
    }
    NSMutableArray *knownAnswers = [NSMutableArray new], *knownActions = [NSMutableArray new];
    NSInteger *answerNumbers = calloc(examples.count * questions + 1, sizeof(NSInteger)), *actionNumbers = calloc(examples.count, sizeof(NSInteger));
    for (NSUInteger row = 0; row < examples.count; row++) {
        actionNumbers[row] = Number(knownActions, actions[row]);
        for (NSUInteger question = 0; question < questions; question++) answerNumbers[row * questions + question] = Number(knownAnswers, examples[row][question]);
    }
    _rootNode = [GKDecisionNode new];
    Fill(_rootNode, GKLearnTree(answerNumbers, actionNumbers, examples.count, questions), attributes, knownAnswers, knownActions, 1);
    free(answerNumbers);
    free(actionNumbers);
    return self;
}
- (instancetype)initWithURL:(NSURL *)url error:(NSError *)error {
    NSData *data = [NSData dataWithContentsOfURL:url];
    GKDecisionTree *tree = data ? [NSKeyedUnarchiver unarchivedObjectOfClass:GKDecisionTree.class fromData:data error:NULL] : nil;
    if ((self = [super init])) {
        _rootNode = tree->_rootNode;
        _randomSource = tree->_randomSource;
    }
    return self;
}
- (BOOL)exportToURL:(NSURL *)url error:(NSError *)error {
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:NULL];
    return data && [data writeToURL:url atomically:YES];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _rootNode = [coder decodeObjectOfClass:GKDecisionNode.class forKey:@"rootNode"];
        _randomSource = [coder decodeObjectOfClass:GKRandomSource.class forKey:@"rand"];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_rootNode forKey:@"rootNode"];
    [coder encodeObject:_randomSource forKey:@"rand"];
}

- (id<NSObject>)findActionForAnswers:(NSDictionary *)answers {
    GKDecisionNode *node = _rootNode;
    while (node && node->_branches.count) node = [node _branchForAnswer:answers[(id)node->_attribute] source:_randomSource ?: GKRandomSource.sharedRandom];
    return node ? node->_attribute : nil;
}
- (NSString *)description {
    NSMutableString *text = [@"\n" mutableCopy];
    [_rootNode _describeAt:0 in:text];
    return text;
}

@end

#pragma mark Strategists

static BOOL IsPlayer(id<GKGameModelPlayer> a, id<GKGameModelPlayer> b) { return a == b || (a && b && a.playerId == b.playerId); }

static GKMovesBlock Moves(void) {
    return ^(id<GKGameModel> model) {
        id<GKGameModelPlayer> player = model.activePlayer;
        return (player ? [model gameModelUpdatesForPlayer:player] : nil) ?: @[];
    };
}
static GKMoveBlock After(void) {
    return ^(id<GKGameModel> model, id<GKGameModelUpdate> move) {
        id<GKGameModel> next = [model copyWithZone:nil];
        [next applyGameModelUpdate:move];
        return next;
    };
}
static GKPositionBlock IsOwnTurn(id<GKGameModelPlayer> player) { return ^(id<GKGameModel> model) { return (NSInteger)IsPlayer(model.activePlayer, player); }; }
static GKPositionBlock Outcome(id<GKGameModelPlayer> player) {
    return ^(id<GKGameModel> model) {
        if ([model respondsToSelector:@selector(isWinForPlayer:)] && [model isWinForPlayer:player]) return (NSInteger)1;
        if ([model respondsToSelector:@selector(isLossForPlayer:)] && [model isLossForPlayer:player]) return (NSInteger)-1;
        return (NSInteger)0;
    };
}

@implementation GKMinmaxStrategist

@synthesize gameModel = _gameModel, randomSource = _randomSource;

- (instancetype)init {
    if ((self = [super init])) _maxLookAheadDepth = 1;
    return self;
}

/// The moves of a player, the best first, with their values set.
// QUIRK: a model that gives no scores gets no move, even if it can tell who has won. Seen on macOS 27.0; pinned by
// `strategists` in the tests.
- (NSArray<id<GKGameModelUpdate>> *)_rankedMovesForPlayer:(id<GKGameModelPlayer>)player {
    NSArray<id<GKGameModelUpdate>> *moves = player ? [_gameModel gameModelUpdatesForPlayer:player] : nil;
    if (!moves.count || _maxLookAheadDepth < 1 || ![_gameModel respondsToSelector:@selector(scoreForPlayer:)]) return @[];
    NSInteger *scores = calloc(moves.count, sizeof(NSInteger));
    GKMinimax([_gameModel copyWithZone:nil], moves, _maxLookAheadDepth, scores, Moves(), After(), IsOwnTurn(player), ^(id<GKGameModel> model) {
        return [model scoreForPlayer:player];
    }, Outcome(player));
    for (NSUInteger index = 0; index < moves.count; index++) moves[index].value = scores[index];
    free(scores);
    return [moves sortedArrayWithOptions:NSSortStable usingComparator:^(id<GKGameModelUpdate> a, id<GKGameModelUpdate> b) {
        return a.value == b.value ? NSOrderedSame : a.value > b.value ? NSOrderedAscending : NSOrderedDescending;
    }];
}
- (id<GKGameModelUpdate>)bestMoveForPlayer:(id<GKGameModelPlayer>)player {
    NSArray<id<GKGameModelUpdate>> *moves = [self _rankedMovesForPlayer:player];
    // Only with a source of random numbers does one of several that are as good come up at random.
    NSUInteger best = 0;
    while (best < moves.count && moves[best].value == moves[0].value) best++;
    return best ? moves[_randomSource ? [_randomSource nextIntWithUpperBound:best] : 0] : nil;
}
- (id<GKGameModelUpdate>)bestMoveForActivePlayer { return [self bestMoveForPlayer:_gameModel.activePlayer]; }
- (id<GKGameModelUpdate>)randomMoveForPlayer:(id<GKGameModelPlayer>)player fromNumberOfBestMoves:(NSInteger)count {
    NSArray<id<GKGameModelUpdate>> *moves = [self _rankedMovesForPlayer:player];
    NSInteger limit = MIN(count, (NSInteger)moves.count);
    return limit > 0 ? moves[[_randomSource ?: GKRandomSource.sharedRandom nextIntWithUpperBound:limit]] : nil;
}

@end

@implementation GKMonteCarloStrategist

@synthesize gameModel = _gameModel, randomSource = _randomSource;

- (instancetype)init {
    if ((self = [super init])) {
        _budget = 15;
        _explorationParameter = 4;
    }
    return self;
}
- (id<GKGameModelUpdate>)bestMoveForActivePlayer {
    id<GKGameModelPlayer> player = _gameModel.activePlayer;
    if (!player) return nil;
    id<GKRandom> source = _randomSource ?: GKRandomSource.sharedRandom;
    NSArray<id<GKGameModelUpdate>> *moves = [_gameModel gameModelUpdatesForPlayer:player];
    id<GKGameModel> start = [_gameModel copyWithZone:nil];
    // The moves from here are tried in order, so that the number of the best one is its place.
    GKMovesBlock movesIn = Moves();
    NSInteger index = GKMonteCarlo(start, _budget, _explorationParameter, ^(NSInteger bound) { return (NSInteger)[source nextIntWithUpperBound:bound]; },
                                   ^(id<GKGameModel> model) { return model == start ? moves ?: @[] : movesIn(model); }, After(), IsOwnTurn(player), Outcome(player));
    return index >= 0 && index < (NSInteger)moves.count ? moves[index] : nil;
}

@end
