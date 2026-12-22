// The constants PCSC exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <PCSC/PCSC.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

SCARD_IO_REQUEST g_rgSCardRawPci = {4, 8};
SCARD_IO_REQUEST g_rgSCardT0Pci = {1, 8};
SCARD_IO_REQUEST g_rgSCardT1Pci = {2, 8};
