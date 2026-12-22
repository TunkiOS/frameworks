#import "Internal.h"

@implementation GKRuleSystem {
    NSMutableArray<GKRule *> *_all, *_waiting, *_done;
    // The facts and how true each is, in the same order.
    NSMutableArray *_known;
    NSMutableArray<NSNumber *> *_grades;
}

- (instancetype)init {
    if ((self = [super init])) {
        _state = [NSMutableDictionary new];
        _all = [NSMutableArray new];
        _waiting = [NSMutableArray new];
        _done = [NSMutableArray new];
        _known = [NSMutableArray new];
        _grades = [NSMutableArray new];
    }
    return self;
}

- (NSArray<GKRule *> *)rules { return [_all copy]; }
- (NSArray<GKRule *> *)agenda { return [_waiting copy]; }
- (NSArray<GKRule *> *)executed { return [_done copy]; }
- (NSArray *)facts { return [_known copy]; }

/// Puts the most important rules first, and those that are as important in the order they came.
static void Sort(NSMutableArray<GKRule *> *rules) {
    [rules sortWithOptions:NSSortStable usingComparator:^(GKRule *a, GKRule *b) {
        return a.salience == b.salience ? NSOrderedSame : a.salience > b.salience ? NSOrderedAscending : NSOrderedDescending;
    }];
}

- (void)addRule:(GKRule *)rule {
    [_all addObject:rule];
    [_waiting addObject:rule];
    Sort(_waiting);
}
- (void)addRulesFromArray:(NSArray<GKRule *> *)rules { for (GKRule *rule in rules) [self addRule:rule]; }
- (void)removeAllRules {
    [_all removeAllObjects];
    [_waiting removeAllObjects];
    [_done removeAllObjects];
}
- (void)reset {
    [_known removeAllObjects];
    [_grades removeAllObjects];
    [_done removeAllObjects];
    [_waiting setArray:_all];
    Sort(_waiting);
}

// QUIRK: the rules whose predicates are true leave the agenda together, before the first of them acts. One that becomes true
// by what another does is carried out when a fact changes, and not otherwise. Seen on macOS 27.0; pinned by `rules` in the tests.
- (void)evaluate {
    NSMutableArray<GKRule *> *ready = [NSMutableArray new];
    for (GKRule *rule in self.agenda) if ([rule evaluatePredicateWithSystem:self]) [ready addObject:rule];
    for (GKRule *rule in ready) [_waiting removeObjectIdenticalTo:rule];
    for (GKRule *rule in ready) {
        [_done addObject:rule];
        [rule performActionWithSystem:self];
    }
}

- (float)gradeForFact:(id<NSObject>)fact {
    NSUInteger index = [_known indexOfObject:fact];
    return index == NSNotFound ? 0 : _grades[index].floatValue;
}
- (float)minimumGradeForFacts:(NSArray *)facts {
    float grade = 1;
    for (id fact in facts) grade = MIN(grade, [self gradeForFact:fact]);
    return grade;
}
- (float)maximumGradeForFacts:(NSArray *)facts {
    float grade = 0;
    for (id fact in facts) grade = MAX(grade, [self gradeForFact:fact]);
    return grade;
}

// QUIRK: a change of a fact evaluates the rules at once, and only a grade over 1 is cut, so asserting a negative one leaves
// it below 0. Seen on macOS 27.0; pinned by `rules` in the tests.
- (void)_changeFact:(id<NSObject>)fact to:(float)grade isRetracted:(BOOL)isRetracted {
    NSUInteger index = [_known indexOfObject:fact];
    if (grade == [self gradeForFact:fact]) return;
    if (isRetracted && grade <= 0) {
        [_known removeObjectAtIndex:index];
        [_grades removeObjectAtIndex:index];
    } else if (index == NSNotFound) {
        [_known addObject:fact];
        [_grades addObject:@(grade)];
    } else {
        _grades[index] = @(grade);
    }
    [self evaluate];
}
- (void)assertFact:(id<NSObject>)fact { [self assertFact:fact grade:1]; }
- (void)assertFact:(id<NSObject>)fact grade:(float)grade { [self _changeFact:fact to:MIN(1, [self gradeForFact:fact] + grade) isRetracted:NO]; }
- (void)retractFact:(id<NSObject>)fact { [self retractFact:fact grade:1]; }
- (void)retractFact:(id<NSObject>)fact grade:(float)grade {
    if ([_known containsObject:fact]) [self _changeFact:fact to:MAX(0, [self gradeForFact:fact] - grade) isRetracted:YES];
}

@end

/// A rule of two blocks.
HIDDEN @interface GKBlockRule : GKRule {
@package
    BOOL (^_test)(GKRuleSystem *);
    void (^_action)(GKRuleSystem *);
}
@end

@implementation GKBlockRule
- (BOOL)evaluatePredicateWithSystem:(GKRuleSystem *)system { return _test(system); }
- (void)performActionWithSystem:(GKRuleSystem *)system { _action(system); }
@end

/// A rule that asserts or retracts a fact if a predicate is true.
HIDDEN @interface GKFactRule : GKNSPredicateRule {
@package
    id<NSObject> _fact;
    float _grade;
    BOOL _isRetracted;
}
@end

@implementation GKFactRule
- (void)performActionWithSystem:(GKRuleSystem *)system {
    if (_isRetracted) [system retractFact:_fact grade:_grade];
    else [system assertFact:_fact grade:_grade];
}
@end

@implementation GKRule

static GKRule *FactRule(NSPredicate *predicate, id<NSObject> fact, float grade, BOOL isRetracted) {
    GKFactRule *rule = [[GKFactRule alloc] initWithPredicate:predicate];
    rule->_fact = fact;
    rule->_grade = grade;
    rule->_isRetracted = isRetracted;
    return rule;
}
+ (instancetype)ruleWithPredicate:(NSPredicate *)predicate assertingFact:(id<NSObject>)fact grade:(float)grade {
    return (id)FactRule(predicate, fact, grade, NO);
}
+ (instancetype)ruleWithPredicate:(NSPredicate *)predicate retractingFact:(id<NSObject>)fact grade:(float)grade {
    return (id)FactRule(predicate, fact, grade, YES);
}
+ (instancetype)ruleWithBlockPredicate:(BOOL (^)(GKRuleSystem *))predicate action:(void (^)(GKRuleSystem *))action {
    GKBlockRule *rule = [GKBlockRule new];
    rule->_test = [predicate copy];
    rule->_action = [action copy];
    return (id)rule;
}
- (BOOL)evaluatePredicateWithSystem:(GKRuleSystem *)system { return NO; }
- (void)performActionWithSystem:(GKRuleSystem *)system {}

@end

@implementation GKNSPredicateRule
- (instancetype)initWithPredicate:(NSPredicate *)predicate {
    if ((self = [super init])) _predicate = predicate;
    return self;
}
// The variables of the predicate are the entries of the state.
- (BOOL)evaluatePredicateWithSystem:(GKRuleSystem *)system { return [_predicate evaluateWithObject:system substitutionVariables:system.state]; }
@end
