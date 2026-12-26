/* What a program is built for: TARGET_OS_* and TARGET_CPU_* are each 1 or 0.
 * Apple's page "TargetConditionals" describes them. Everything here comes
 * from the compiler's target. */
#ifndef _SYSROOT_TARGET_CONDITIONALS_H
#define _SYSROOT_TARGET_CONDITIONALS_H

/* Every Apple system is a TARGET_OS_MAC, and every one but macOS and
 * DriverKit a TARGET_OS_IPHONE. Mac Catalyst is iOS in another environment. */
#define TARGET_OS_MAC 1

#if __is_target_os(driverkit)
#define TARGET_OS_DRIVERKIT 1
#else
#define TARGET_OS_DRIVERKIT 0
#endif

#if __is_target_os(macos)
#define TARGET_OS_OSX 1
#define TARGET_OS_IPHONE 0
#elif TARGET_OS_DRIVERKIT
#define TARGET_OS_OSX 0
#define TARGET_OS_IPHONE 0
#else
#define TARGET_OS_OSX 0
#define TARGET_OS_IPHONE 1
#endif

#if __is_target_os(ios)
#define TARGET_OS_IOS 1
#else
#define TARGET_OS_IOS 0
#endif

#if __is_target_os(tvos)
#define TARGET_OS_TV 1
#else
#define TARGET_OS_TV 0
#endif

#if __is_target_os(watchos)
#define TARGET_OS_WATCH 1
#else
#define TARGET_OS_WATCH 0
#endif

#if __is_target_os(xros)
#define TARGET_OS_VISION 1
#else
#define TARGET_OS_VISION 0
#endif

#if __is_target_environment(macabi)
#define TARGET_OS_MACCATALYST 1
#else
#define TARGET_OS_MACCATALYST 0
#endif

#if __is_target_environment(simulator)
#define TARGET_OS_SIMULATOR 1
#else
#define TARGET_OS_SIMULATOR 0
#endif

/* A system on a device other than a Mac. */
#undef TARGET_OS_EMBEDDED
#if TARGET_OS_IPHONE && !TARGET_OS_SIMULATOR && !TARGET_OS_MACCATALYST
#define TARGET_OS_EMBEDDED 1
#else
#define TARGET_OS_EMBEDDED 0
#endif

/* Other companies' systems, for code that is built for them too. */
#define TARGET_OS_WINDOWS 0
#define TARGET_OS_WIN32 0
#define TARGET_OS_LINUX 0
#define TARGET_OS_UNIX 0
#define TARGET_OS_RTKIT 0

/* The processor. */
#ifdef __arm64__
#define TARGET_CPU_ARM64 1
#define TARGET_CPU_X86_64 0
#else
#define TARGET_CPU_ARM64 0
#define TARGET_CPU_X86_64 1
#endif
#define TARGET_CPU_ARM 0
#define TARGET_CPU_X86 0
#define TARGET_CPU_PPC 0
#define TARGET_CPU_PPC64 0
#define TARGET_CPU_68K 0
#define TARGET_CPU_MIPS 0
#define TARGET_CPU_SPARC 0
#define TARGET_CPU_ALPHA 0

/* Whether constants that differ between iOS and the Intel Mac have iOS's
 * values, as they do on every system but the latter. */
#if TARGET_CPU_X86_64 && (TARGET_OS_OSX || TARGET_OS_MACCATALYST)
#define TARGET_ABI_USES_IOS_VALUES 0
#else
#define TARGET_ABI_USES_IOS_VALUES 1
#endif

/* The runtime: Mach-O, 64-bit, little-endian. */
#define TARGET_RT_MAC_MACHO 1
#define TARGET_RT_MAC_CFM 0
#define TARGET_RT_64_BIT 1
#define TARGET_RT_LITTLE_ENDIAN 1
#define TARGET_RT_BIG_ENDIAN 0

#endif
