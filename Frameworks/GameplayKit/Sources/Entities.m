#import "Internal.h"

@implementation GKComponent

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [super init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] init]; }

- (GKEntity *)entity { return _owner; }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds {}
- (void)didAddToEntity {}
- (void)willRemoveFromEntity {}

@end

@implementation GKEntity {
    NSMutableArray<GKComponent *> *_all;
}

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)entity { return [self new]; }
- (instancetype)init {
    if ((self = [super init])) _all = [NSMutableArray new];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSArray *components = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, GKComponent.class, nil] forKey:@"_components"];
    for (GKComponent *component in components) [self addComponent:component];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:self.components forKey:@"_components"]; }
- (id)copyWithZone:(NSZone *)zone {
    GKEntity *copy = [[self.class allocWithZone:zone] init];
    for (GKComponent *component in _all) {
        // They were with an entity already, so they are not told.
        GKComponent *twin = [component copy];
        twin->_owner = copy;
        [copy->_all addObject:twin];
    }
    return copy;
}

- (NSArray<GKComponent *> *)components { return [_all copy]; }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds {
    for (GKComponent *component in self.components) [component updateWithDeltaTime:seconds];
}

// QUIRK: only a component of exactly the class counts, not one of a subclass; and the one that another takes the place of is
// not told. Seen on macOS 27.0; pinned by `entities` in the tests.
- (GKComponent *)componentForClass:(Class)componentClass {
    for (GKComponent *component in _all) if (component.class == componentClass) return component;
    return nil;
}
- (void)addComponent:(GKComponent *)component {
    if (!component) return;
    GKComponent *old = [self componentForClass:component.class];
    if (old) [_all removeObjectIdenticalTo:old];
    [_all addObject:component];
    component->_owner = self;
    [component didAddToEntity];
}
- (void)removeComponentForClass:(Class)componentClass {
    GKComponent *component = [self componentForClass:componentClass];
    if (!component) return;
    [component willRemoveFromEntity];
    component->_owner = nil;
    [_all removeObjectIdenticalTo:component];
}

@end

@implementation GKComponentSystem {
    NSMutableArray<GKComponent *> *_all;
}

- (instancetype)initWithComponentClass:(Class)componentClass {
    if ((self = [super init])) _componentClass = componentClass;
    return self;
}
- (NSArray *)components { return [_all copy]; }
- (id)objectAtIndexedSubscript:(NSUInteger)index { return [_all ?: @[] objectAtIndex:index]; }
- (void)addComponent:(GKComponent *)component {
    if (component.class != _componentClass) [NSException raise:NSInvalidArgumentException format:@"component class is not supported by this system"];
    if (!_all) _all = [NSMutableArray new];
    [_all addObject:component];
}
- (void)addComponentWithEntity:(GKEntity *)entity {
    GKComponent *component = [entity componentForClass:_componentClass];
    if (component) [self addComponent:component];
}
- (void)removeComponentWithEntity:(GKEntity *)entity {
    GKComponent *component = [entity componentForClass:_componentClass];
    if (component) [self removeComponent:component];
}
- (void)removeComponent:(GKComponent *)component { [_all removeObject:component]; }
- (void)updateWithDeltaTime:(NSTimeInterval)seconds {
    for (GKComponent *component in self.components) [component updateWithDeltaTime:seconds];
}
- (Class)classForGenericArgumentAtIndex:(NSUInteger)index { return _componentClass; }
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id __unsafe_unretained *)buffer count:(NSUInteger)length {
    return [_all countByEnumeratingWithState:state objects:buffer count:length];
}

@end

#pragma mark States

@interface GKState () {
@package
    __weak GKStateMachine *_machine;
}
@end

@implementation GKState
+ (instancetype)state { return [self new]; }
- (instancetype)init { return [super init]; }
- (GKStateMachine *)stateMachine { return _machine; }
- (BOOL)isValidNextState:(Class)stateClass { return YES; }
- (void)didEnterWithPreviousState:(GKState *)previousState {}
- (void)updateWithDeltaTime:(NSTimeInterval)seconds {}
- (void)willExitWithNextState:(GKState *)nextState {}
@end

@implementation GKStateMachine {
    NSArray<GKState *> *_states;
}

+ (instancetype)stateMachineWithStates:(NSArray<GKState *> *)states { return [[self alloc] initWithStates:states]; }
- (instancetype)initWithStates:(NSArray<GKState *> *)states {
    if ((self = [super init])) {
        _states = [states copy];
        for (GKState *state in _states) state->_machine = self;
    }
    return self;
}
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { [_currentState updateWithDeltaTime:seconds]; }
- (GKState *)stateForClass:(Class)stateClass {
    for (GKState *state in _states) if (state.class == stateClass) return state;
    return nil;
}
- (BOOL)canEnterState:(Class)stateClass { return !_currentState || [_currentState isValidNextState:stateClass]; }
// QUIRK: a class that the current state allows but the machine has no state of leaves the machine without a state, and that
// counts as entering. Seen on macOS 27.0; pinned by `states` in the tests.
- (BOOL)enterState:(Class)stateClass {
    if (![self canEnterState:stateClass]) return NO;
    GKState *previous = _currentState, *next = [self stateForClass:stateClass];
    [previous willExitWithNextState:next];
    _currentState = next;
    [next didEnterWithPreviousState:previous];
    return YES;
}

@end

#pragma mark Scenes

@implementation GKScene {
    NSMutableArray<GKEntity *> *_all;
    NSMutableDictionary<NSString *, GKGraph *> *_named;
}

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)sceneWithFileNamed:(NSString *)name { return [self _sceneWithFileNamed:name rootNode:nil]; }
+ (instancetype)sceneWithFileNamed:(NSString *)name rootNode:(id<GKSceneRootNodeType>)rootNode { return [self _sceneWithFileNamed:name rootNode:rootNode]; }
+ (instancetype)_sceneWithFileNamed:(NSString *)name rootNode:(id<GKSceneRootNodeType>)rootNode {
    NSString *path = name.isAbsolutePath ? name : [NSBundle.mainBundle pathForResource:name ofType:nil];
    for (NSString *type in @[@"sks", @"scn"]) path = path ?: [NSBundle.mainBundle pathForResource:name ofType:type];
    NSData *data = path ? [NSData dataWithContentsOfFile:path] : nil;
    if (!data) return nil;
    NSKeyedUnarchiver *unarchiver = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL];
    unarchiver.requiresSecureCoding = NO;
    unarchiver.decodingFailurePolicy = NSDecodingFailurePolicySetErrorAndReturn;
    id root = [unarchiver decodeObjectForKey:NSKeyedArchiveRootObjectKey];
    // A scene's file has either one of these, or only the nodes.
    GKScene *scene = [root isKindOfClass:self] ? root : nil;
    if (!scene && [root conformsToProtocol:@protocol(GKSceneRootNodeType)]) {
        scene = [self new];
        scene.rootNode = root;
    }
    if (rootNode) scene.rootNode = rootNode;
    return scene;
}
- (instancetype)init {
    if ((self = [super init])) {
        _all = [NSMutableArray new];
        _named = [NSMutableDictionary new];
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSSet *classes = [NSSet setWithObjects:NSArray.class, NSDictionary.class, NSString.class, GKEntity.class, GKGraph.class, nil];
    [_all setArray:[coder decodeObjectOfClasses:classes forKey:@"_entities"] ?: @[]];
    [_named setDictionary:[coder decodeObjectOfClasses:classes forKey:@"_graphs"] ?: @{}];
    if (!coder.requiresSecureCoding) _rootNode = [coder decodeObjectForKey:@"_rootNode"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.entities forKey:@"_entities"];
    [coder encodeObject:_named forKey:@"_graphs"];
    if (_rootNode && !coder.requiresSecureCoding && [_rootNode conformsToProtocol:@protocol(NSCoding)]) [coder encodeObject:_rootNode forKey:@"_rootNode"];
}
// QUIRK: a copy has copies of the entities, and no root node. Seen on macOS 27.0; pinned by `scenes` in the tests.
- (id)copyWithZone:(NSZone *)zone {
    GKScene *copy = [[self.class allocWithZone:zone] init];
    for (GKEntity *entity in _all) [copy addEntity:[entity copy]];
    for (NSString *name in _named) [copy addGraph:[_named[name] copy] name:name];
    return copy;
}

- (NSArray<GKEntity *> *)entities { return [_all copy]; }
- (NSDictionary<NSString *, GKGraph *> *)graphs { return [_named copy]; }
- (void)addEntity:(GKEntity *)entity { [_all addObject:entity]; }
- (void)removeEntity:(GKEntity *)entity { [_all removeObject:entity]; }
- (void)addGraph:(GKGraph *)graph name:(NSString *)name { _named[name] = graph; }
- (void)removeGraph:(NSString *)name { [_named removeObjectForKey:name]; }

@end
