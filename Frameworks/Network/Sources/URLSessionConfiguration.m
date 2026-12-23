#import <Network/Network.h>
#import <Network/NSURLSession+Network.h>
#import <objc/runtime.h>

// The proxies are kept with the configuration. Sessions don't use them.
@implementation NSURLSessionConfiguration (Network)

- (NSArray<nw_proxy_config_t> *)proxyConfigurations {
    return objc_getAssociatedObject(self, @selector(proxyConfigurations)) ?: @[];
}

- (void)setProxyConfigurations:(NSArray<nw_proxy_config_t> *)proxies {
    objc_setAssociatedObject(self, @selector(proxyConfigurations), proxies, OBJC_ASSOCIATION_COPY);
}

@end
