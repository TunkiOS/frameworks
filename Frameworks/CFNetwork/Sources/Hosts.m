#import "Internal.h"
#import <arpa/inet.h>
#import <ifaddrs.h>
#import <net/if.h>
#import <netdb.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

#if !__has_include(<Foundation/NSHost.h>)
// iOS exports the class without a header for it.
@interface NSHost : NSObject
@property (nullable, readonly, copy) NSString *name, *address, *localizedName;
@property (readonly, copy) NSArray<NSString *> *names, *addresses;
@end
#endif

/// An address as text; nil if it isn't one of the internet's.
static NSString *TextOfAddress(const struct sockaddr *address) {
    if (!address || (address->sa_family != AF_INET && address->sa_family != AF_INET6)) return nil;
    char text[NI_MAXHOST];
    return getnameinfo(address, address->sa_len, text, sizeof text, NULL, 0, NI_NUMERICHOST) == 0 ? @(text) : nil;
}
/// The name of an address; nil if it has none.
static NSString *NameOfAddress(const struct sockaddr *address) {
    char name[NI_MAXHOST];
    return getnameinfo(address, address->sa_len, name, sizeof name, NULL, 0, NI_NAMEREQD) == 0 ? @(name) : nil;
}
static void Add(NSMutableArray<NSString *> *list, NSString *item) { if (item && ![list containsObject:item]) [list addObject:item]; }

/// The names and addresses are looked up when the host is made.
@implementation NSHost {
    NSArray<NSString *> *_allNames, *_allAddresses;
    NSString *_ownName;
}

- (instancetype)cfn_initWithNames:(NSArray *)known addresses:(NSArray *)places ownName:(NSString *)ownName INITIALIZER {
    if ((self = [super init])) {
        _allNames = [known copy];
        _allAddresses = [places copy];
        _ownName = [ownName copy];
    }
    return self;
}
- (instancetype)init { return [self cfn_initWithNames:@[] addresses:@[] ownName:nil]; }

/// Looks up a name or an address. A name comes after the ones that its addresses have.
+ (instancetype)cfn_lookUp:(NSString *)text isAddress:(BOOL)isAddress {
    NSMutableArray *known = [NSMutableArray array], *places = [NSMutableArray array];
    struct addrinfo hints = {.ai_socktype = SOCK_STREAM, .ai_flags = isAddress ? AI_NUMERICHOST : 0}, *found = NULL;
    if (text.length && getaddrinfo(text.UTF8String, NULL, &hints, &found) == 0) {
        struct addrinfo numeric = {.ai_flags = AI_NUMERICHOST}, *same = NULL;
        BOOL isNumeric = getaddrinfo(text.UTF8String, NULL, &numeric, &same) == 0;
        if (same) freeaddrinfo(same);
        if (!isNumeric) Add(known, text);
        for (struct addrinfo *next = found; next; next = next->ai_next) {
            Add(places, TextOfAddress(next->ai_addr));
            if (isNumeric) Add(known, NameOfAddress(next->ai_addr));
        }
        // QUIRK: a host that is asked for by name has that name, even if it is an address. Observed on macOS 27.0; TestHosts pins it.
        if (!isAddress) Add(known, text);
        freeaddrinfo(found);
    }
    return [[self alloc] cfn_initWithNames:known addresses:places ownName:nil];
}

+ (instancetype)currentHost {
    NSMutableArray *known = [NSMutableArray array], *places = [NSMutableArray array];
    char name[NI_MAXHOST] = "";
    gethostname(name, sizeof name - 1);
    NSString *own = @(name);
    if (own.length) [known addObject:own];
    struct ifaddrs *all = NULL;
    if (getifaddrs(&all) == 0) {
        for (struct ifaddrs *next = all; next; next = next->ifa_next) if (next->ifa_flags & IFF_UP) Add(places, TextOfAddress(next->ifa_addr));
        freeifaddrs(all);
    }
    Add(known, @"localhost");
    return [[self alloc] cfn_initWithNames:known addresses:places ownName:[own componentsSeparatedByString:@"."].firstObject];
}
+ (instancetype)hostWithName:(NSString *)name { return [self cfn_lookUp:name isAddress:NO]; }
+ (instancetype)hostWithAddress:(NSString *)address { return [self cfn_lookUp:address isAddress:YES]; }

- (NSString *)name { return _allNames.firstObject; }
- (NSArray<NSString *> *)names { return _allNames; }
- (NSString *)address { return _allAddresses.firstObject; }
- (NSArray<NSString *> *)addresses { return _allAddresses; }
- (NSString *)localizedName { return _ownName; }

/// Hosts are the same if they share an address. QUIRK: isEqual: doesn't say so. Observed on macOS 27.0; TestHosts pins it.
- (BOOL)isEqualToHost:(NSHost *)host { return host == self || [_allAddresses firstObjectCommonWithArray:host.addresses] != nil; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@ %p> %@ (%@ %@)", self.class, self, self.name, _allNames, _allAddresses]; }

// There is no cache any more.
+ (void)setHostCacheEnabled:(BOOL)flag {}
+ (BOOL)isHostCacheEnabled { return NO; }
+ (void)flushHostCache {}
@end
