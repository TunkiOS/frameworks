#import <QuartzCore/CAStateController.h>
#import <objc/runtime.h>

@implementation CALayer (CAStates)

- (NSArray<CAState *> *)states { return objc_getAssociatedObject(self, @selector(states)); }
- (void)setStates:(NSArray<CAState *> *)states { objc_setAssociatedObject(self, @selector(states), states, OBJC_ASSOCIATION_COPY); }

- (CAState *)stateWithName:(NSString *)name {
    for (CAState *state in self.states) if ([state.name isEqual:name]) return state;
    return nil;
}

- (void)addState:(CAState *)state { self.states = [self.states ?: @[] arrayByAddingObject:state]; }

- (void)removeState:(CAState *)state {
    NSMutableArray *states = [self.states mutableCopy];
    [states removeObjectIdenticalTo:state];
    self.states = states;
}

- (NSSet<CAState *> *)dependentStatesOfState:(CAState *)state {
    NSMutableSet *found = [NSMutableSet setWithObject:state], *names = [NSMutableSet set];
    if (state.name) [names addObject:state.name];
    NSUInteger count;
    do {
        count = found.count;
        for (CAState *other in self.states) {
            if (!other.basedOn || ![names containsObject:other.basedOn]) continue;
            [found addObject:other];
            if (other.name) [names addObject:other.name];
        }
    } while (found.count > count);
    return found;
}

@end
