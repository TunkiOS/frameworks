#import <UIKit/UIKit.h>
#import <objc/runtime.h>

@interface UISymbolEffectCompletionContext ()
- (instancetype)_initFinished:(BOOL)finished sender:(nullable id)sender effect:(nullable NSSymbolEffect *)effect contentTransition:(nullable NSSymbolContentTransition *)contentTransition;
@end

/// An effect kept on a view, with what to run when it ends.
@interface _UIKitSymbolEffectEntry : NSObject
@property (nonatomic, strong) NSSymbolEffect *effect;
@property (nonatomic, copy, nullable) dispatch_block_t ended;
@end

@implementation _UIKitSymbolEffectEntry
@end

/// What the Swift methods of the same names call, so that effects added in
/// either language are kept in one list.
@interface UIImageView (UIKitSymbolEffectStore)
- (void)_addSymbolEffectOfClass:(nullable Class)kind ended:(nullable dispatch_block_t)ended;
- (void)_removeSymbolEffectOfClass:(nullable Class)kind removed:(nullable dispatch_block_t)removed;
@end

static const char UIKitSymbolEffectEntriesKey;

/// The effects on the view, oldest first.
static NSMutableArray<_UIKitSymbolEffectEntry *> *EntriesOfView(UIImageView *view) {
    NSMutableArray *entries = objc_getAssociatedObject(view, &UIKitSymbolEffectEntriesKey);
    if (entries == nil) {
        entries = [NSMutableArray array];
        objc_setAssociatedObject(view, &UIKitSymbolEffectEntriesKey, entries, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return entries;
}

/// Runs a block on a later turn of the main queue: the next one, or for an
/// effect that was on the view, the one after, so that a removal's own
/// handler comes first.
static void RunLater(dispatch_block_t block, BOOL late) {
    if (block == nil) return;
    dispatch_async(dispatch_get_main_queue(), late ? ^{ dispatch_async(dispatch_get_main_queue(), block); } : block);
}

/// A block that tells a handler the effect ended unfinished, or nil without a handler.
static dispatch_block_t UnfinishedCall(UISymbolEffectCompletion completion, NSSymbolEffect *effect, UIImageView *view) {
    if (completion == nil) return nil;
    __weak UIImageView *sender = view;
    return ^{
        completion([[UISymbolEffectCompletionContext alloc] _initFinished:NO sender:sender effect:effect contentTransition:nil]);
    };
}

/// Takes the oldest effect of the class off the view, if there is one.
static _UIKitSymbolEffectEntry *TakeEffectOfClass(Class kind, UIImageView *view) {
    NSMutableArray<_UIKitSymbolEffectEntry *> *entries = EntriesOfView(view);
    for (NSUInteger index = 0; index < entries.count; index++) {
        _UIKitSymbolEffectEntry *entry = entries[index];
        if ([(id)entry.effect class] != kind) continue;
        [entries removeObjectAtIndex:index];
        return entry;
    }
    return nil;
}

/// Ends the effect of the class that is on the view, and keeps a new one.
static void KeepEffect(NSSymbolEffect *effect, dispatch_block_t ended, UIImageView *view) {
    RunLater(TakeEffectOfClass([(id)effect class], view).ended, YES);
    _UIKitSymbolEffectEntry *entry = [_UIKitSymbolEffectEntry new];
    entry.effect = effect;
    entry.ended = ended;
    [EntriesOfView(view) addObject:entry];
}

// QUIRK: symbol effects are never drawn, as on a view out of a window. An
// effect stays until it is removed, a bounce included, whether Swift or
// Objective-C added it: the view has one list for both. It ends, unfinished,
// when an effect of its class is removed or added, or when every effect is
// removed, from either language. A removal calls its own handler, unfinished,
// even when no effect of the class was there, one main-queue turn before the
// ended effect's. An effect's handler is told the copy of the effect the view
// kept. An Objective-C removal's handler is told that same object, with the
// configuration the effect was added with, and a copy of its argument only
// when there was nothing to remove. A content transition calls no handler.
// Observed with probes on Mac Catalyst 27.0 (the kept configuration by
// listing NSSymbolPulseEffect's properties through the runtime and reading
// the layer one), pinned by runImageViewSymbolEffectTests. The pulse, bounce,
// variable color, wiggle, rotate and breathe effects behave so; the system's
// scale, appear, disappear and draw effects call their handlers in other
// ways, which are not reproduced here.
@implementation UIImageView (UIImageViewSymbolEffects)

// An effect added from Swift is kept as a plain effect of the matching
// class: its Swift configuration has no Objective-C form here.
- (void)_addSymbolEffectOfClass:(Class)kind ended:(dispatch_block_t)ended {
    // The Symbols classes are found by name: UIKit does not link Symbols.
    Class base = objc_getClass("NSSymbolEffect");
    if (base == Nil || ![kind isSubclassOfClass:base] || ![kind respondsToSelector:@selector(effect)]) return;
    KeepEffect([kind performSelector:@selector(effect)], ended, self);
}

- (void)_removeSymbolEffectOfClass:(Class)kind removed:(dispatch_block_t)removed {
    RunLater(removed, NO);
    if (kind != Nil) RunLater(TakeEffectOfClass(kind, self).ended, YES);
}

- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect {
    [self addSymbolEffect:symbolEffect options:nil animated:YES completion:nil];
}

- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options {
    [self addSymbolEffect:symbolEffect options:options animated:YES completion:nil];
}

- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options animated:(BOOL)animated {
    [self addSymbolEffect:symbolEffect options:options animated:animated completion:nil];
}

- (void)addSymbolEffect:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options animated:(BOOL)animated completion:(UISymbolEffectCompletion)completionHandler {
    if (symbolEffect == nil) return;
    NSSymbolEffect *kept = [(id)symbolEffect copy];
    KeepEffect(kept, UnfinishedCall(completionHandler, kept, self), self);
}

- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect {
    [self removeSymbolEffectOfType:symbolEffect options:nil animated:YES completion:nil];
}

- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options {
    [self removeSymbolEffectOfType:symbolEffect options:options animated:YES completion:nil];
}

- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options animated:(BOOL)animated {
    [self removeSymbolEffectOfType:symbolEffect options:options animated:animated completion:nil];
}

- (void)removeSymbolEffectOfType:(NSSymbolEffect *)symbolEffect options:(NSSymbolEffectOptions *)options animated:(BOOL)animated completion:(UISymbolEffectCompletion)completionHandler {
    if (symbolEffect == nil) return;
    _UIKitSymbolEffectEntry *entry = TakeEffectOfClass([(id)symbolEffect class], self);
    NSSymbolEffect *told = entry != nil ? entry.effect : [(id)symbolEffect copy];
    RunLater(UnfinishedCall(completionHandler, told, self), NO);
    RunLater(entry.ended, YES);
}

- (void)removeAllSymbolEffects {
    [self removeAllSymbolEffectsWithOptions:nil animated:YES];
}

- (void)removeAllSymbolEffectsWithOptions:(NSSymbolEffectOptions *)options {
    [self removeAllSymbolEffectsWithOptions:options animated:YES];
}

- (void)removeAllSymbolEffectsWithOptions:(NSSymbolEffectOptions *)options animated:(BOOL)animated {
    NSMutableArray<_UIKitSymbolEffectEntry *> *entries = EntriesOfView(self);
    NSArray<_UIKitSymbolEffectEntry *> *ended = [entries copy];
    [entries removeAllObjects];
    for (_UIKitSymbolEffectEntry *entry in ended) RunLater(entry.ended, YES);
}

- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(NSSymbolContentTransition *)transition {
    [self setSymbolImage:symbolImage withContentTransition:transition options:nil completion:nil];
}

- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(NSSymbolContentTransition *)transition options:(NSSymbolEffectOptions *)options {
    [self setSymbolImage:symbolImage withContentTransition:transition options:options completion:nil];
}

- (void)setSymbolImage:(UIImage *)symbolImage withContentTransition:(NSSymbolContentTransition *)transition options:(NSSymbolEffectOptions *)options completion:(UISymbolEffectCompletion)completionHandler {
    self.image = symbolImage;
}

@end
