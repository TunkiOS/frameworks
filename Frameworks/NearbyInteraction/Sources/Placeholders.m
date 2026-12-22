// Placeholder bodies for what NearbyInteraction declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <NearbyInteraction/NearbyInteraction.h>
#import <NearbyInteraction/NIAlgorithmConvergenceStatusReason.h>
#import <NearbyInteraction/NIBody.h>
#import <NearbyInteraction/NIConfiguration.h>
#import <NearbyInteraction/NIDLTDOAMeasurement.h>
#import <NearbyInteraction/NIDeviceCapability.h>
#import <NearbyInteraction/NIError.h>
#import <NearbyInteraction/NIExport.h>
#import <NearbyInteraction/NINearbyObject.h>
#import <NearbyInteraction/NISession.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "NearbyInteraction: %s is not implemented\n", name);
    abort();
}
