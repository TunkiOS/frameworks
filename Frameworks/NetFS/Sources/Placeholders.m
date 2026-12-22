// Placeholder bodies for what NetFS declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <NetFS/NetFS.h>
#import <NetFS/NetFSPlugin.h>
#import <NetFS/NetFSUtil.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "NetFS: %s is not implemented\n", name);
    abort();
}

char * NetFSCFStringtoCString(CFStringRef argument0) { Stop(__func__); }
CFURLRef NetFSCopyURLForRemountingVolume(CFURLRef localPathURL) { Stop(__func__); }
ULONG NetFSInterface_AddRef(void * argument0) { Stop(__func__); }
ULONG NetFSInterface_Release(void * argument0) { Stop(__func__); }
int NetFSMountURLAsync(CFURLRef url, CFURLRef mountpath, CFStringRef user, CFStringRef passwd, CFMutableDictionaryRef open_options, CFMutableDictionaryRef mount_options, AsyncRequestID *requestID, dispatch_queue_t dispatchq, NetFSMountURLBlock mount_report) { Stop(__func__); }
int NetFSMountURLCancel(AsyncRequestID requestID) { Stop(__func__); }
CFStringRef NetFSMountURLProbe(CFStringRef hostname) { Stop(__func__); }
int NetFSMountURLSync(CFURLRef url, CFURLRef mountpath, CFStringRef user, CFStringRef passwd, CFMutableDictionaryRef open_options, CFMutableDictionaryRef mount_options, CFArrayRef *mountpoints) { Stop(__func__); }
HRESULT NetFSQueryInterface(void * argument0, REFIID iid, LPVOID * ppv) { Stop(__func__); }
NetFSInterface *NetFS_CreateInterface(CFUUIDRef factoryID, void *interfaceFTbl) { Stop(__func__); }
