#import "Internal.h"
#import <DiskArbitration/DiskArbitration.h>
#import <IOKit/IOKitLib.h>

__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"DiskArbitration\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

// QUIRK: CFGetTypeID asks an Objective-C object for its _cfTypeID, as CoreGraphics' types rely on here. The numbers only have to
// differ from other types'. Pinned by the public tests ("types").
enum { PodTypeID = 0x69506F64, PodPreferenceTypeID };

/// The object behind an iPodRef.
HIDDEN @interface PodDevice : NSObject
@property (nonatomic) uint64_t identifier;
@property (nonatomic, copy) NSURL *mountPoint;
@property (nonatomic, copy) NSString *name, *revision;
@end
@implementation PodDevice
- (CFTypeID)_cfTypeID { return PodTypeID; }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:PodDevice.class] && ((PodDevice *)object).identifier == _identifier; }
- (NSUInteger)hash { return (NSUInteger)_identifier; }
@end

/// The object behind an iPodPreferenceRef.
HIDDEN @interface PodPreference : NSObject
@property (nonatomic) id values;
@end
@implementation PodPreference
- (CFTypeID)_cfTypeID { return PodPreferenceTypeID; }
@end

static PodDevice *device(iPodRef reference) {
    id object = (__bridge id)reference;
    return [object isKindOfClass:PodDevice.class] ? object : nil;
}
static PodPreference *preference(iPodPreferenceRef reference) {
    id object = (__bridge id)reference;
    return [object isKindOfClass:PodPreference.class] ? object : nil;
}

CFTypeID iPodGetTypeID(void) { return PodTypeID; }
CFTypeID iPodPreferenceGetTypeID(void) { return PodPreferenceTypeID; }

#pragma mark Registration

int iPodRegisterWithServer(CFRunLoopRef runLoop, CFTypeRef modes, iPodCallback callback, void *context) { return runLoop && callback ? 0 : kiPodParameterError; }
int iPodUnregisterFromServer(void) { return 0; }

#pragma mark Devices

/// The serial number of the device that a disk is on, from the USB or FireWire device above it.
static NSString *serialOfDisk(DADiskRef disk) {
    io_service_t media = DADiskCopyIOMedia(disk);
    if (!media) return nil;
    id serial = nil;
    for (NSString *key in @[@"USB Serial Number", @"GUID"]) {
        serial = CFBridgingRelease(IORegistryEntrySearchCFProperty(media, kIOServicePlane, (__bridge CFStringRef)key, NULL, kIORegistryIterateRecursively | kIORegistryIterateParents));
        if (serial) break;
    }
    IOObjectRelease(media);
    if ([serial isKindOfClass:NSNumber.class]) return [NSString stringWithFormat:@"%llX", [serial unsignedLongLongValue]];
    return [serial isKindOfClass:NSString.class] ? serial : nil;
}

int iPodCopyConnected(CFArrayRef *iPods) {
    if (!iPods) return kiPodParameterError;
    NSMutableArray *result = [NSMutableArray new];
    DASessionRef session = DASessionCreate(NULL);
    if (!session) return kiPodNoneConnectedError;
    for (NSURL *url in [NSFileManager.defaultManager mountedVolumeURLsIncludingResourceValuesForKeys:nil options:0]) {
        DADiskRef disk = DADiskCreateFromVolumePath(NULL, session, (__bridge CFURLRef)url);
        if (!disk) continue;
        NSDictionary *description = CFBridgingRelease(DADiskCopyDescription(disk));
        if (PodIsPod(description[(__bridge id)kDADiskDescriptionDeviceVendorKey], description[(__bridge id)kDADiskDescriptionDeviceModelKey])) {
            PodDevice *pod = [PodDevice new];
            pod.mountPoint = url;
            pod.name = description[(__bridge id)kDADiskDescriptionVolumeNameKey] ?: url.lastPathComponent;
            pod.revision = description[(__bridge id)kDADiskDescriptionDeviceRevisionKey] ?: @"";
            pod.identifier = PodNumberOfSerial(serialOfDisk(disk) ?: url.path);
            [result addObject:pod];
        }
        CFRelease(disk);
    }
    CFRelease(session);
    // QUIRK: without an iPod this is an error, and the array isn't set. Observed on macOS 27.0 with none connected, before and after
    // registering, and pinned by the public tests ("no iPod").
    if (!result.count) return kiPodNoneConnectedError;
    *iPods = CFBridgingRetain([result copy]);
    return 0;
}

uint64_t iPodGetUniqueID(iPodRef iPod) { return device(iPod).identifier; }

int iPodCopyMountpoint(iPodRef iPod, CFURLRef *url) {
    if (!device(iPod) || !url) return kiPodParameterError;
    *url = CFBridgingRetain(device(iPod).mountPoint);
    return 0;
}
int iPodCopyName(iPodRef iPod, CFStringRef *name) {
    if (!device(iPod) || !name) return kiPodParameterError;
    *name = CFBridgingRetain(device(iPod).name);
    return 0;
}
int iPodCopyRevision(iPodRef iPod, CFStringRef *revision) {
    if (!device(iPod) || !revision) return kiPodParameterError;
    *revision = CFBridgingRetain(device(iPod).revision);
    return 0;
}

// Nothing else here uses the iPod, so that there is nobody to keep out.
int iPodAquireLock(iPodRef iPod) { return device(iPod) ? 0 : kiPodParameterError; }
int iPodReleaseLock(iPodRef iPod) { return device(iPod) ? 0 : kiPodParameterError; }

#pragma mark Preferences

int iPodCopyPreferences(iPodRef iPod, iPodPreferenceRef *preferences) {
    if (!device(iPod) || !preferences) return kiPodParameterError;
    PodPreference *copy = [PodPreference new];
    copy.values = PodPreferencesCreate(device(iPod).identifier);
    *preferences = (iPodPreferenceRef)CFBridgingRetain(copy);
    return 0;
}
int iPodSetPreferences(iPodRef iPod, iPodPreferenceRef preferences) {
    if (!device(iPod) || !preference(preferences)) return kiPodParameterError;
    PodPreferencesKeep(preference(preferences).values, device(iPod).identifier);
    return 0;
}
void iPodPreferenceGetValue(iPodPreferenceRef preferences, int key, uint8_t *value) {
    int kept = preference(preferences) ? PodPreferencesGet(preference(preferences).values, key) : -1;
    if (value && kept >= 0) *value = (uint8_t)kept;
}
void iPodPreferenceSetValue(iPodPreferenceRef preferences, int key, const uint8_t *value) {
    if (value && preference(preferences)) PodPreferencesSet(preference(preferences).values, key, *value);
}
