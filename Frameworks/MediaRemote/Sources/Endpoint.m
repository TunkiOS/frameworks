#import <MediaRemote/MediaRemote.h>

__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

@implementation MRAVEndpoint
- (NSArray *)outputDevices { return @[]; }
- (NSArray *)personalOutputDevices { return nil; }
- (id)groupLeader { return nil; }
- (BOOL)isLocalEndpoint { return NO; }
- (BOOL)isConnected { return NO; }
- (BOOL)canModifyGroupMembership { return NO; }
- (NSString *)description { return [NSString stringWithFormat:@"<%@: %p, %@ (%@)>", self.class, self, self.localizedName, self.uniqueIdentifier]; }
@end

@implementation MRAVLocalEndpoint

- (instancetype)init {
    if ((self = [super init])) self.uniqueIdentifier = @"LOCAL";
    return self;
}
+ (MRAVLocalEndpoint *)sharedLocalEndpoint {
    static MRAVLocalEndpoint *endpoint;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ endpoint = [MRAVLocalEndpoint new]; });
    return endpoint;
}
+ (MRAVLocalEndpoint *)sharedLocalEndpointForRoutingContextWithUID:(NSString *)identifier {
    if (!identifier) return self.sharedLocalEndpoint;
    static NSMutableDictionary<NSString *, MRAVLocalEndpoint *> *endpoints;
    @synchronized(MRAVLocalEndpoint.class) {
        if (!endpoints) endpoints = [NSMutableDictionary dictionary];
        MRAVLocalEndpoint *endpoint = endpoints[identifier];
        if (!endpoint) endpoints[identifier] = endpoint = [MRAVLocalEndpoint new];
        return endpoint;
    }
}

- (BOOL)isLocalEndpoint { return YES; }
- (BOOL)isConnected { return YES; }

@end

MRAVEndpoint *MRAVEndpointGetLocalEndpoint(NSString *routingContext) { return [MRAVLocalEndpoint sharedLocalEndpointForRoutingContextWithUID:routingContext]; }
BOOL MRAVEndpointIsLocalEndpoint(MRAVEndpoint *endpoint) { return endpoint.isLocalEndpoint; }
BOOL MRAVEndpointCanModifyGroupMembership(MRAVEndpoint *endpoint) { return endpoint.canModifyGroupMembership; }
CFStringRef MRAVEndpointCopyLocalizedName(MRAVEndpoint *endpoint) { return (CFStringRef)CFBridgingRetain(endpoint.localizedName); }
CFStringRef MRAVEndpointCopyUniqueIdentifier(MRAVEndpoint *endpoint) { return (CFStringRef)CFBridgingRetain(endpoint.uniqueIdentifier); }
CFArrayRef MRAVEndpointCopyOutputDevices(MRAVEndpoint *endpoint) { return (CFArrayRef)CFBridgingRetain(endpoint.outputDevices); }

NSInteger MRActiveEndpointTypeForCurrentApplication(void) { return 0; }
void MRAVEndpointResolveActiveSystemEndpointWithType(NSInteger type, double timeout, dispatch_queue_t queue, void (^completion)(MRAVEndpoint *)) {
    if (completion) dispatch_async(queue ?: dispatch_get_main_queue(), ^{ completion(nil); });
}
