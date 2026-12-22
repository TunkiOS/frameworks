// The constants CarbonCore exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CarbonCore/CarbonCore.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"DiskArbitration\"");

const CFStringRef kFSOperationBytesCompleteKey = CFSTR("kFSOperationBytesDoneKey");
const CFStringRef kFSOperationBytesRemainingKey = CFSTR("kFSOperationBytesRemainingKey");
const CFStringRef kFSOperationObjectsCompleteKey = CFSTR("kFSOperationObjectsDoneKey");
const CFStringRef kFSOperationObjectsRemainingKey = CFSTR("kFSOperationObjectsRemainingKey");
const CFStringRef kFSOperationThroughputKey = CFSTR("kFSOperationThroughput");
const CFStringRef kFSOperationTotalBytesKey = CFSTR("kFSOperationTotalBytesKey");
const CFStringRef kFSOperationTotalObjectsKey = CFSTR("kFSOperationTotalObjectsKey");
const CFStringRef kFSOperationTotalUserVisibleObjectsKey = CFSTR("kFSOperationTotalUserVisibleObjectsKey");
const CFStringRef kFSOperationUserVisibleObjectsCompleteKey = CFSTR("kFSOperationUserVisibleObjectsDoneKey");
const CFStringRef kFSOperationUserVisibleObjectsRemainingKey = CFSTR("kFSOperationUserVisibleObjectsRemainingKey");
const double_t pi = 3.1415926535897931;
