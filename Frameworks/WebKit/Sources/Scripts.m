#import "Internal.h"

// Scripts that programs add to pages, and what they say back.

@implementation WKContentWorldConfiguration

- (instancetype)init {
    if ((self = [super init])) _legacyBuiltinOverridesEnabled = _inspectable = YES;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    WKContentWorldConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy.allowAccessingClosedShadowRoots = self.allowAccessingClosedShadowRoots;
    copy.autofillScriptingEnabled = self.autofillScriptingEnabled;
    copy.elementUserInfoEnabled = self.elementUserInfoEnabled;
    copy.legacyBuiltinOverridesEnabled = self.legacyBuiltinOverridesEnabled;
    copy.nodeSnapshotCreationEnabled = self.nodeSnapshotCreationEnabled;
    copy.jsHandleCreationEnabled = self.jsHandleCreationEnabled;
    copy.inspectable = self.inspectable;
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeBool:self.allowAccessingClosedShadowRoots forKey:@"allowAccessToClosedShadowRoots"];
    [coder encodeBool:self.autofillScriptingEnabled forKey:@"allowAutofill"];
    [coder encodeBool:self.elementUserInfoEnabled forKey:@"allowElementUserInfo"];
    [coder encodeBool:!self.legacyBuiltinOverridesEnabled forKey:@"disableLegacyBuiltinOverrides"];
    [coder encodeBool:self.nodeSnapshotCreationEnabled forKey:@"allowNodeSnapshotCreation"];
    [coder encodeBool:self.jsHandleCreationEnabled forKey:@"allowJSHandleCreation"];
    [coder encodeBool:self.inspectable forKey:@"inspectable"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        self.allowAccessingClosedShadowRoots = [coder decodeBoolForKey:@"allowAccessToClosedShadowRoots"];
        self.autofillScriptingEnabled = [coder decodeBoolForKey:@"allowAutofill"];
        self.elementUserInfoEnabled = [coder decodeBoolForKey:@"allowElementUserInfo"];
        self.legacyBuiltinOverridesEnabled = ![coder decodeBoolForKey:@"disableLegacyBuiltinOverrides"];
        self.nodeSnapshotCreationEnabled = [coder decodeBoolForKey:@"allowNodeSnapshotCreation"];
        self.jsHandleCreationEnabled = [coder decodeBoolForKey:@"allowJSHandleCreation"];
        self.inspectable = [coder decodeBoolForKey:@"inspectable"];
    }
    return self;
}

@end

@implementation WKContentWorld

/// The world that is always the same one for a name, which begins with a letter for those without one.
static WKContentWorld *World(NSString *kind, NSString *name) {
    static NSMutableDictionary<NSString *, WKContentWorld *> *worlds;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ worlds = [NSMutableDictionary new]; });
    @synchronized(worlds) {
        NSString *key = [kind stringByAppendingString:name ?: @""];
        WKContentWorld *world = worlds[key];
        if (!world) {
            world = worlds[key] = [WKContentWorld alloc];
            world->_name = [name copy];
        }
        return world;
    }
}
+ (WKContentWorld *)pageWorld { return World(@"page", nil); }
+ (WKContentWorld *)defaultClientWorld { return World(@"client", nil); }
+ (WKContentWorld *)worldWithName:(NSString *)name { return World(@"named ", name); }
+ (WKContentWorld *)worldWithConfiguration:(WKContentWorldConfiguration *)configuration { return [self alloc]; }

@end

@implementation WKUserScript

- (instancetype)initWithSource:(NSString *)source injectionTime:(WKUserScriptInjectionTime)time forMainFrameOnly:(BOOL)isForMainFrameOnly {
    return [self initWithSource:source injectionTime:time forMainFrameOnly:isForMainFrameOnly inContentWorld:WKContentWorld.pageWorld];
}
- (instancetype)initWithSource:(NSString *)source injectionTime:(WKUserScriptInjectionTime)time forMainFrameOnly:(BOOL)isForMainFrameOnly
                inContentWorld:(WKContentWorld *)world {
    if ((self = [super init])) {
        _source = [source copy];
        _injectionTime = time;
        _forMainFrameOnly = isForMainFrameOnly;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return self; }

@end

@implementation WKUserContentController {
    NSMutableArray<WKUserScript *> *_userScripts;
    NSMutableArray<WKContentRuleList *> *_ruleLists;
    /// Those of each world, by name.
    NSMapTable<WKContentWorld *, NSMutableDictionary<NSString *, id> *> *_handlers, *_buffers;
}

- (instancetype)init {
    if ((self = [super init])) {
        _userScripts = [NSMutableArray new];
        _ruleLists = [NSMutableArray new];
        _handlers = [NSMapTable strongToStrongObjectsMapTable];
        _buffers = [NSMapTable strongToStrongObjectsMapTable];
    }
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
// QUIRK: an archived one is empty. Observed on macOS 27.0; `testSettings` pins it.
- (void)encodeWithCoder:(NSCoder *)coder {}
- (instancetype)initWithCoder:(NSCoder *)coder { return [self init]; }

- (NSArray<WKUserScript *> *)userScripts { return [_userScripts copy]; }
- (void)addUserScript:(WKUserScript *)script { [_userScripts addObject:script]; }
- (void)removeAllUserScripts { [_userScripts removeAllObjects]; }

static NSMutableDictionary<NSString *, id> *Named(NSMapTable *table, WKContentWorld *world) {
    NSMutableDictionary *named = [table objectForKey:world];
    if (!named) [table setObject:named = [NSMutableDictionary new] forKey:world];
    return named;
}
- (void)addHandler:(id)handler world:(WKContentWorld *)world name:(NSString *)name {
    NSMutableDictionary *handlers = Named(_handlers, world);
    if (handlers[name]) [NSException raise:NSInvalidArgumentException format:@"Attempt to add script message handler with name '%@' when one already exists.", name];
    handlers[name] = handler ?: NSNull.null;
}
- (void)addScriptMessageHandler:(id<WKScriptMessageHandler>)handler name:(NSString *)name { [self addHandler:handler world:WKContentWorld.pageWorld name:name]; }
- (void)addScriptMessageHandler:(id<WKScriptMessageHandler>)handler contentWorld:(WKContentWorld *)world name:(NSString *)name {
    [self addHandler:handler world:world name:name];
}
- (void)addScriptMessageHandlerWithReply:(id<WKScriptMessageHandlerWithReply>)handler contentWorld:(WKContentWorld *)world name:(NSString *)name {
    [self addHandler:handler world:world name:name];
}
- (void)removeScriptMessageHandlerForName:(NSString *)name { [self removeScriptMessageHandlerForName:name contentWorld:WKContentWorld.pageWorld]; }
- (void)removeScriptMessageHandlerForName:(NSString *)name contentWorld:(WKContentWorld *)world { [[_handlers objectForKey:world] removeObjectForKey:name]; }
- (void)removeAllScriptMessageHandlersFromContentWorld:(WKContentWorld *)world { [_handlers removeObjectForKey:world]; }
- (void)removeAllScriptMessageHandlers { [_handlers removeAllObjects]; }

- (void)addContentRuleList:(WKContentRuleList *)list {
    if (![_ruleLists containsObject:list]) [_ruleLists addObject:list];
}
- (void)removeContentRuleList:(WKContentRuleList *)list { [_ruleLists removeObject:list]; }
- (void)removeAllContentRuleLists { [_ruleLists removeAllObjects]; }

- (void)addBuffer:(NSData *)buffer name:(NSString *)name contentWorld:(WKContentWorld *)world { Named(_buffers, world)[name] = [buffer copy]; }
- (void)removeBufferWithName:(NSString *)name contentWorld:(WKContentWorld *)world { [[_buffers objectForKey:world] removeObjectForKey:name]; }

@end

// Pages make these. Without an engine, nobody does.

@implementation WKScriptMessage
@end

@implementation WKFormInfo
@end

@implementation WKDOMNodeSnapshot
@end

@implementation WKJSHandle
- (void)getWindowProxyFrameWithCompletionHandler:(void (^)(WKFrameInfo *))completionHandler {
    WKLater(^{ completionHandler(nil); });
}
- (id)copyWithZone:(NSZone *)zone { return self; }
@end
