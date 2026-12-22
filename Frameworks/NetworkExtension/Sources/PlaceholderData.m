// The constants NetworkExtension exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <NetworkExtension/NetworkExtension.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Network\"");
__asm__(".linker_option \"-framework\", \"Security\"");

NSString *const _Nonnull NEAppProxyErrorDomain = @"NEAppProxyFlowErrorDomain";
NSString *const _Nonnull NEDNSProxyConfigurationDidChangeNotification = @"com.apple.networkextension.dns-proxy-configuration-changed";
NSString *const _Nonnull NEDNSProxyErrorDomain = @"NEDNSProxyErrorDomain";
NSString *const _Nonnull NEDNSSettingsConfigurationDidChangeNotification = @"com.apple.networkextension.dns-settings-configuration-changed";
NSString *const _Nonnull NEDNSSettingsErrorDomain = @"NEDNSSettingsErrorDomain";
NSString *const _Nonnull NEFilterConfigurationDidChangeNotification = @"com.apple.networkextension.filter-configuration-changed";
NSString *const _Nonnull NEFilterErrorDomain = @"NEFilterErrorDomain";
NSString *const NERelayClientErrorDomain = @"NERelayClientErrorDomain";
NSString *const NERelayConfigurationDidChangeNotification = @"com.apple.networkextension.relay-configuration-changed";
NSString *const NERelayErrorDomain = @"NERelayErrorDomain";
NSString *const NETunnelProviderErrorDomain = @"NETunnelProviderErrorDomain";
NSString *const NEVPNConfigurationChangeNotification = @"com.apple.networkextension.app-configuration-changed";
NSString *const NEVPNConnectionErrorDomain = @"NEVPNConnectionErrorDomain";
NSString *const NEVPNConnectionStartOptionPassword = @"AuthPassword";
NSString *const NEVPNConnectionStartOptionUsername = @"AuthName";
NSString *const NEVPNErrorDomain = @"NEVPNErrorDomain";
NSString *const NEVPNStatusDidChangeNotification = @"com.apple.networkextension.statuschanged";
