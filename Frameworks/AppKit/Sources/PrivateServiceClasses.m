#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <unistd.h>

// Private objects that serve a whole program: key bindings, preferences
// windows, the Services menu, elements of another process's interface, and
// the Core Data side of a controller. The names, methods and defaults were
// observed on macOS 27.0 through the runtime and by calling them, and are
// pinned by PrivateClassTests.

// MARK: - Key bindings

@interface _AppKitKeyBindingSupport : NSObject
@property (class, readonly) NSDictionary<NSString *, id> *standardDictionary;
- (instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary;
- (BOOL)interpretEvent:(NSEvent *)event forClient:(id)client asText:(BOOL)asText;
@end

/// Turns keys into commands and text by a dictionary of bindings.
@interface NSKeyBindingManager : NSObject
@property (nonatomic, copy) NSDictionary<NSString *, id> *dictionary;
@end

static NSInteger CommandRepeatCount = 1;

@implementation NSKeyBindingManager {
    _AppKitKeyBindingSupport *_support;
}
/// The manager of the standard bindings.
+ (NSKeyBindingManager *)sharedKeyBindingManager {
    static NSKeyBindingManager *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        shared = [[NSKeyBindingManager alloc] init];
        shared->_dictionary = [_AppKitKeyBindingSupport.standardDictionary copy];
        shared->_support = [[_AppKitKeyBindingSupport alloc] initWithDictionary:nil];
    });
    return shared;
}
/// The manager of a drag, which only knows the keys that cancel it.
+ (NSKeyBindingManager *)draggingKeyBindingManager {
    static NSKeyBindingManager *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        shared = [[NSKeyBindingManager alloc] initWithDictionary:@{@"\x1B": @"cancelOperation:", @"@.": @"cancelOperation:"}];
    });
    return shared;
}
/// The client's own manager, when it has one, or the shared one.
+ (NSKeyBindingManager *)keyBindingManagerForClient:(id)client {
    SEL own = NSSelectorFromString(@"keyBindingManager");
    if ([client respondsToSelector:own]) {
        NSKeyBindingManager *(*send)(id, SEL) = (void *)[client methodForSelector:own];
        return send(client, own) ?: [self sharedKeyBindingManager];
    }
    return [self sharedKeyBindingManager];
}
+ (void)interpretKeyEvents:(NSArray<NSEvent *> *)events sender:(id)sender {
    [[self keyBindingManagerForClient:sender] interpretKeyEvents:events forClient:sender];
}
+ (NSInteger)repeatCount { return CommandRepeatCount; }
+ (void)setRepeatCountForNextCommand:(NSInteger)count { CommandRepeatCount = count; }
+ (void)cancel { CommandRepeatCount = 1; }

- (instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary {
    if ((self = [super init])) self.dictionary = dictionary;
    return self;
}
- (void)setDictionary:(NSDictionary<NSString *, id> *)dictionary {
    _dictionary = [dictionary copy];
    _support = [[_AppKitKeyBindingSupport alloc] initWithDictionary:_dictionary ?: @{}];
}
/// Sends the client the commands and text the keys give.
- (void)interpretKeyEvents:(NSArray<NSEvent *> *)events forClient:(id)client {
    for (NSEvent *event in events) [_support interpretEvent:event forClient:client asText:YES];
}
/// Sends the client a bound key's commands, and answers whether it is bound.
- (BOOL)interpretEventAsCommand:(NSEvent *)event forClient:(id)client {
    return [_support interpretEvent:event forClient:client asText:NO];
}
- (void)interpretEventAsText:(NSEvent *)event forClient:(id)client {
    SEL insert = NSSelectorFromString(@"insertText:");
    if (event.characters.length > 0 && [client respondsToSelector:insert]) {
        void (*send)(id, SEL, id) = (void *)[client methodForSelector:insert];
        send(client, insert, event.characters);
    }
}
/// Nothing to send: text is not held back.
- (void)flushTextForClient:(id)client {}
@end

// MARK: - Preferences

/// The window of a program's preferences, one module at a time.
@interface NSPreferences : NSObject
@end

static Class DefaultPreferencesClass;

@implementation NSPreferences
// QUIRK: preferences cannot be made any more: init answers nil, for a subclass
// too, and so the shared ones are always nil; observed on macOS 27.0, pinned by
// PrivateClassTests.
+ (NSPreferences *)sharedPreferences { return nil; }
+ (Class)defaultPreferencesClass { return DefaultPreferencesClass; }
+ (void)setDefaultPreferencesClass:(Class)cls { DefaultPreferencesClass = cls; }
- (instancetype)init { return nil; }
// QUIRK: the window is named after the program and has buttons; observed on
// macOS 27.0, pinned by PrivateClassTests.
- (NSString *)windowTitle {
    NSString *name = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleName"] ?: NSProcessInfo.processInfo.processName;
    return [name stringByAppendingString:@" Settings"];
}
- (BOOL)usesButtons { return YES; }
@end

/// One pane of a preferences window.
@interface NSPreferencesModule : NSObject
@property (nonatomic) NSSize minSize;
@property (nonatomic, strong) NSView *preferencesView;
@end

@implementation NSPreferencesModule
+ (instancetype)sharedInstance {
    static NSMutableDictionary<NSString *, id> *instances;
    @synchronized([NSPreferencesModule class]) {
        if (instances == nil) instances = [NSMutableDictionary dictionary];
        NSString *name = NSStringFromClass(self);
        if (instances[name] == nil) instances[name] = [[self alloc] init];
        return instances[name];
    }
}
- (BOOL)isResizable { return YES; }
- (BOOL)hasChangesPending { return NO; }
- (BOOL)moduleCanBeRemoved { return YES; }
- (BOOL)preferencesWindowShouldClose { return YES; }
- (NSString *)helpAnchor { return nil; }
- (NSString *)helpBook { return nil; }
- (NSString *)preferencesNibName { return NSStringFromClass([self class]); }
- (NSString *)titleForIdentifier:(NSString *)identifier { return identifier; }
- (NSImage *)imageForPreferenceNamed:(NSString *)name {
    return [NSImage imageNamed:name] ?: [NSImage imageNamed:NSImageNameApplicationIcon];
}
- (NSView *)viewForPreferenceNamed:(NSString *)name { return self.preferencesView; }
- (void)initializeFromDefaults {}
- (void)saveChanges {}
- (void)didChange {}
- (void)willBeDisplayed {}
- (void)moduleWasInstalled {}
- (void)moduleWillBeRemoved {}
@end

// MARK: - Services

/// A service another program offers. There are none here, so an entry says nothing.
@interface _NSServiceEntry : NSObject <NSCopying>
@property (nonatomic, copy) NSString *keyEquivalent;
@end

@implementation _NSServiceEntry
- (instancetype)init {
    if ((self = [super init])) _keyEquivalent = @"";
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    _NSServiceEntry *copy = [[[self class] allocWithZone:zone] init];
    copy.keyEquivalent = _keyEquivalent;
    return copy;
}
- (NSString *)bundleIdentifier { return nil; }
- (NSString *)bundlePath { return nil; }
- (NSString *)title { return nil; }
- (NSString *)localizedTitle { return nil; }
@end

/// Fills the Services menu; with no services it adds nothing.
@interface _NSServicesMenuUpdater : NSObject
@end

@implementation _NSServicesMenuUpdater
- (void)populateMenu:(NSMenu *)menu withServiceEntries:(NSArray *)entries forDisplay:(BOOL)display {}
@end

// MARK: - Accessibility

/// Stands for an accessibility element of another process. No accessibility
/// server carries the elements here: a token names this process and the
/// element, and an element made from one keeps only its process.
@interface NSAccessibilityRemoteUIElement : NSObject
@property (nonatomic, strong) id windowUIElement;
@property (nonatomic, strong) id topLevelUIElement;
@property (nonatomic, strong) NSView *presenterView;
@property (nonatomic, readonly) pid_t processIdentifier;
@end

static BOOL RemoteUIApplication;

@implementation NSAccessibilityRemoteUIElement
+ (BOOL)isRemoteUIApp { return RemoteUIApplication; }
+ (void)setRemoteUIApp:(BOOL)remote { RemoteUIApplication = remote; }
+ (void)registerRemoteUIProcessIdentifier:(pid_t)process {}
+ (void)unregisterRemoteUIProcessIdentifier:(pid_t)process {}
+ (NSData *)remoteTokenForLocalUIElement:(id)element {
    if (element == nil) return nil;
    uint64_t token[2] = {(uint64_t)getpid(), (uint64_t)(uintptr_t)(__bridge void *)element};
    return [NSData dataWithBytes:token length:sizeof(token)];
}
- (instancetype)initWithRemoteToken:(NSData *)token {
    if ((self = [super init]) && token.length >= sizeof(uint64_t)) {
        uint64_t process = 0;
        [token getBytes:&process length:sizeof(process)];
        _processIdentifier = (pid_t)process;
    }
    return self;
}
- (NSArray<NSString *> *)accessibilityAttributeNames { return @[NSAccessibilityWindowAttribute, NSAccessibilityTopLevelUIElementAttribute]; }
- (id)accessibilityAttributeValue:(NSString *)attribute {
    if ([attribute isEqualToString:NSAccessibilityWindowAttribute]) return _windowUIElement;
    if ([attribute isEqualToString:NSAccessibilityTopLevelUIElementAttribute]) return _topLevelUIElement;
    return nil;
}
- (BOOL)accessibilityIsAttributeSettable:(NSString *)attribute { return NO; }
- (BOOL)accessibilityIsIgnored { return NO; }
- (id)accessibilityHitTest:(NSPoint)point { return self; }
- (id)accessibilityFocusedUIElement { return self; }
@end

// MARK: - Managed objects

/// What an object controller archives of the Core Data entity it manages.
@interface _NSManagedProxy : NSObject <NSCoding>
@property (nonatomic, copy) NSString *entityName;
@property (nonatomic, copy) NSPredicate *fetchPredicate;
@property (nonatomic, copy) NSArray<NSSortDescriptor *> *sortDescriptors;
@property (nonatomic, strong) id managedObjectContext;
@end

@implementation _NSManagedProxy
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        _entityName = [[coder decodeObjectForKey:@"NSEntityName"] copy];
        _fetchPredicate = [[coder decodeObjectForKey:@"NSFetchPredicate"] copy];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    if (_entityName != nil) [coder encodeObject:_entityName forKey:@"NSEntityName"];
    if (_fetchPredicate != nil) [coder encodeObject:_fetchPredicate forKey:@"NSFetchPredicate"];
}
@end
#endif
