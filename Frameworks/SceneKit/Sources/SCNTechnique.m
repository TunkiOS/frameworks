// Programs and techniques. They keep what a program gives them; the drawing here doesn't run them.
#import "Internal.h"

@implementation SCNProgram {
    NSMutableDictionary<NSString *, NSArray *> *_semantics;
    NSMutableDictionary<NSString *, NSArray *> *_buffers;
    __unsafe_unretained id<SCNProgramDelegate> _delegate;
}
@synthesize delegate = _delegate;
- (instancetype)init {
    if ((self = [super init])) {
        _opaque = YES;
        _semantics = [NSMutableDictionary new];
        _buffers = [NSMutableDictionary new];
    }
    return self;
}
+ (instancetype)program { return [self new]; }
- (void)handleBindingOfBufferNamed:(NSString *)name frequency:(SCNBufferFrequency)frequency usingBlock:(SCNBufferBindingBlock)block {
    _buffers[name] = @[@(frequency), [block copy]];
}
- (void)setSemantic:(NSString *)semantic forSymbol:(NSString *)symbol options:(NSDictionary *)options { _semantics[symbol] = semantic ? @[semantic, options ?: @{}] : nil; }
- (NSString *)semanticForSymbol:(NSString *)symbol { return _semantics[symbol][0]; }
- (id)copyWithZone:(NSZone *)zone {
    SCNProgram *copy = [[self class] new];
    SCNXCopyState(self, copy);
    [copy->_semantics setDictionary:_semantics];
    [copy->_buffers setDictionary:_buffers];
    copy->_delegate = _delegate;
    return copy;
}
SCNX_CODING
@end

@implementation SCNTechnique {
    NSDictionary *_dictionaryRepresentation;
    SCNXAnimator *_animator;
    NSMutableDictionary *_ownValues;
    NSMutableDictionary *_bindings;
}
+ (SCNTechnique *)techniqueWithDictionary:(NSDictionary<NSString *, id> *)dictionary {
    if (!dictionary) return nil;
    SCNTechnique *technique = [self new];
    technique->_dictionaryRepresentation = [dictionary copy];
    return technique;
}
/// One technique with the passes of each, in order. Passes with the same name get the technique's number.
+ (SCNTechnique *)techniqueBySequencingTechniques:(NSArray<SCNTechnique *> *)techniques {
    if (!techniques.count) return nil;
    NSMutableDictionary *passes = [NSMutableDictionary dictionary], *symbols = [NSMutableDictionary dictionary], *targets = [NSMutableDictionary dictionary];
    NSMutableArray *sequence = [NSMutableArray array];
    NSUInteger number = 0;
    SCNTechnique *whole = [self new];
    whole->_ownValues = [NSMutableDictionary new];
    for (SCNTechnique *technique in techniques) {
        NSDictionary *one = technique.dictionaryRepresentation;
        for (NSString *name in one[@"sequence"]) {
            NSString *unique = passes[name] ? [NSString stringWithFormat:@"%@-%lu", name, (unsigned long)number] : name;
            passes[unique] = one[@"passes"][name];
            [sequence addObject:unique];
        }
        [symbols addEntriesFromDictionary:one[@"symbols"] ?: @{}];
        [targets addEntriesFromDictionary:one[@"targets"] ?: @{}];
        [whole->_ownValues addEntriesFromDictionary:technique->_ownValues ?: @{}];
        number++;
    }
    whole->_dictionaryRepresentation = @{@"passes": passes, @"sequence": sequence, @"symbols": symbols, @"targets": targets};
    return whole;
}
- (NSDictionary<NSString *, id> *)dictionaryRepresentation { return _dictionaryRepresentation ?: @{}; }
SCNX_ANIMATABLE
SCNX_OWN_KEYS
- (void)handleBindingOfSymbol:(NSString *)symbol usingBlock:(SCNBindingBlock)block {
    if (!_bindings) _bindings = [NSMutableDictionary new];
    _bindings[symbol] = [block copy];
}
- (id)objectForKeyedSubscript:(id)key { return _ownValues[key]; }
- (void)setObject:(id)object forKeyedSubscript:(id<NSCopying>)key {
    if (!_ownValues) _ownValues = [NSMutableDictionary new];
    _ownValues[key] = object;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNTechnique *copy = [[self class] new];
    SCNXCopyState(self, copy);
    copy->_ownValues = [_ownValues mutableCopy];
    copy->_bindings = [_bindings mutableCopy];
    return copy;
}
SCNX_CODING
@end
