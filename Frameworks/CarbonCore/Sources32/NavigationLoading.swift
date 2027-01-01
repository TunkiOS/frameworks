// Navigation.h's calls for loading Navigation Services, which the 32-bit
// CarbonCore exports, off Apple platforms. The dialogs themselves are
// HIToolbox's; nothing is loaded for them ahead of time.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// Loads Navigation Services ahead of its first use: there is nothing to load, so it only succeeds.
@c(NavLoad)
public func navLoad() -> Int16 { 0 }

/// Lets go of what NavLoad loaded: nothing.
@c(NavUnload)
public func navUnload() -> Int16 { 0 }

/// Whether Navigation Services can run on this system: always, since it needs nothing the system might lack.
@c(NavServicesCanRun)
public func navServicesCanRun() -> UInt8 { 1 }
#endif
