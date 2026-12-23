// The conditions under which the system destroys a scene's session. It is
// written in Objective-C because its two class methods are visionOS-only,
// so Swift on iOS and Mac Catalyst cannot see them to implement them.

#import <UIKit/UIKit.h>

@interface UISceneDestructionCondition ()
@property (nonatomic, copy) NSString *kind;
- (instancetype)initWithKind:(NSString *)kind;
@end

@implementation UISceneDestructionCondition

- (instancetype)initWithKind:(NSString *)kind {
    if ((self = [super init])) _kind = [kind copy];
    return self;
}

+ (instancetype)conditionOfKind:(NSString *)kind {
    return [[self alloc] initWithKind:kind];
}

+ (instancetype)userInitiatedDismissal {
    return [self conditionOfKind:@"userInitiatedDismissal"];
}

+ (instancetype)systemDisconnection {
    return [self conditionOfKind:@"systemDisconnection"];
}

// A copy is a new condition of the same kind.
- (id)copyWithZone:(NSZone *)zone {
    return [[self class] conditionOfKind:self.kind];
}

// Conditions are equal when they are of the same kind.
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:[UISceneDestructionCondition class]]) return NO;
    NSString *other = ((UISceneDestructionCondition *)object).kind;
    return other == self.kind || [other isEqualToString:self.kind];
}

- (NSUInteger)hash {
    return self.kind.hash;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<UISceneDestructionCondition: %p> %@", self, self.kind];
}

@end
