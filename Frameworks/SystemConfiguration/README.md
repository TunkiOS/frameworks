# SystemConfiguration

An implementation of [SystemConfiguration](https://developer.apple.com/documentation/systemconfiguration): how the machine is connected to
networks, how that is configured, and whether something can be reached. It exports the public C interface of the system's library for
64-bit macOS, and is built for Mac Catalyst and iOS too.

## What works

- **Reachability** of addresses and names: the flags of a target, and callbacks on a run loop or a queue when they change.
- **The dynamic store**: sessions, reading keys and patterns, and notifications of keys that change. It has the interfaces with their
  addresses, the default routes, what the resolver was told, the services, the machine's names and the user.
- **Preferences**: values, paths and links, in the program's copy of a file.
- **Network configuration** in preferences: sets, services, their protocols, and the interfaces, with layers on top of them.

The rules are in the module `SystemConfigurationPrivate`, which needs no Apple framework. The sources here ask the kernel for the
interfaces and routes, and give the rules the C interface.

If the system has no preferences of its networks, there is one set, "Automatic", with a service for each interface. The service has
the interface's name as its identifier.

## What is different

- No daemon stands behind the library, so each program puts the store together itself. It looks at the network when the kernel announces
  a change, or every two seconds if the kernel can't.
- Nobody can write: neither to the store nor to files of preferences. Those functions fail as they do for a program without privileges,
  and the callback of preferences is never called.
- A name other than "localhost" is not looked up. It counts as reachable if there is a default route.
- The store has no leases (`SCDynamicStoreCopyDHCPInfo` finds none), no proxies and no link qualities.
- Interfaces are named after their kind and not after the port they are at. Bridges, bonds and VLANs are not among them.
- The limits of `SCNetworkInterfaceCopyMTU` are -1, which stands for unknown.
- `CNCopyCurrentNetworkInfo` always answers `NULL`.
- The remaining 50 placeholders stop the program: network connections (`SCNetworkConnection…`) but for their type, bonds and VLANs
  (`SCBond…`, `SCVLAN…`), media and extended configuration of interfaces, `DHCPClientPreferences…`, and the functions about portals
  (`CNSetSupportedSSIDs`, `CNMarkPortal…`).

## What the headers leave out

- Exports that no public header declares, and any Swift interface.

## Tests

`Private/Tests` tests the rules, and `Tests/main.m` the public interface. The latter holds for the system's framework too. It writes nothing:

```sh
swift test --filter SystemConfigurationPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SystemConfiguration
clang -fobjc-arc Frameworks/SystemConfiguration/Tests/main.m -framework SystemConfiguration -framework Foundation -o .build/system-configuration-tests
Scripts/check-scaffold.py SystemConfiguration
```
