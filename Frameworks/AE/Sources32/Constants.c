// The strings AE exports on Linux: the keys of what a remote process resolver tells of a process.
// Core Foundation's constant strings can't be made by the compiler here, so these are made as the
// library loads.
#if !defined(__APPLE__)
#include <stdint.h>

typedef const struct __CFString *CFStringRef;
extern CFStringRef CFStringCreateWithCString(const void *allocator, const char *text, uint32_t encoding);

CFStringRef kAERemoteProcessNameKey, kAERemoteProcessProcessIDKey, kAERemoteProcessURLKey, kAERemoteProcessUserIDKey;

__attribute__((constructor)) static void AEMakeConstants(void) {
    const uint32_t ascii = 0x0600;
    kAERemoteProcessNameKey = CFStringCreateWithCString(0, "name", ascii);
    kAERemoteProcessProcessIDKey = CFStringCreateWithCString(0, "pid", ascii);
    kAERemoteProcessURLKey = CFStringCreateWithCString(0, "url", ascii);
    kAERemoteProcessUserIDKey = CFStringCreateWithCString(0, "uid", ascii);
}
#endif
