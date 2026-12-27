// The conditions under which the system destroys a scene's session. It is
// written in Objective-C because its two class methods are visionOS-only,
// so Swift on iOS and Mac Catalyst cannot see them to implement them.

#import <UIKit/UIKit.h>

// QUIRK: a condition can be archived, though the SDK does not declare it: the archive keeps the number of its kind.
// One made with init is a dismissal by the user. Observed on Mac Catalyst 27.0, pinned by runValueArchivingTests.
@interface UISceneDestructionCondition () <NSSecureCoding>
@property (nonatomic, copy) NSString *kind;
- (instancetype)initWithKind:(NSString *)kind;
@end

/// The kinds, each at the number an archive has for it.
static NSArray<NSString *> *DestructionKinds(void) {
    return @[@"userInitiatedDismissal", @"systemDisconnection"];
}

@implementation UISceneDestructionCondition

- (instancetype)initWithKind:(NSString *)kind {
    if ((self = [super init])) _kind = [kind copy];
    return self;
}

- (instancetype)init {
    return [self initWithKind:DestructionKinds()[0]];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:[DestructionKinds() indexOfObject:self.kind] forKey:@"UISceneDestructionConditionKind"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSInteger number = [coder decodeIntegerForKey:@"UISceneDestructionConditionKind"];
    if (number < 0 || number >= (NSInteger)DestructionKinds().count) return nil;
    return [self initWithKind:DestructionKinds()[number]];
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
