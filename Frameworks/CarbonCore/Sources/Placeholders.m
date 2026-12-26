// Placeholder bodies for what CarbonCore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CarbonCore/CarbonCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"DiskArbitration\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CarbonCore: %s is not implemented\n", name);
    abort();
}

OSErr GetComponentPublicResourceList(OSType resourceType, SInt16 resourceID, SInt32 flags, ComponentDescription *cd, GetMissingComponentResourceUPP missingProc, void *refCon, void *atomContainerPtr) { Stop(__func__); }
OSErr RegisterComponentFileRef(const FSRef *ref, SInt16 global) { Stop(__func__); }
OSErr RegisterComponentFileRefEntries(const FSRef *ref, SInt16 global, const ComponentDescription *toRegister, UInt32 registerCount) { Stop(__func__); }
Component RegisterComponentResource(ComponentResourceHandle cr, SInt16 global) { Stop(__func__); }
SInt32 RegisterComponentResourceFile(SInt16 resRefNum, SInt16 global) { Stop(__func__); }
