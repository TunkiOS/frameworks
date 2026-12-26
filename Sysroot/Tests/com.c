/* The macros on HRESULT of <CoreFoundation/CFPlugInCOM.h>. com.txt is what
   the macOS SDK's headers give, on macOS 27.0. */
#include <CoreFoundation/CFPlugInCOM.h>
#include <stdio.h>

int main(void) {
    const HRESULT results[] = { S_OK, 1, -1, (HRESULT)0x80004005, (HRESULT)0x9FFF1234, 0x7fffffff };
    for (int i = 0; i < 6; i++) {
        HRESULT h = results[i];
        printf("%08x: succeeded %d, failed %d, code %x, facility %x, severity %x\n", (unsigned)h, SUCCEEDED(h) != 0,
               FAILED(h) != 0, (unsigned)HRESULT_CODE(h), (unsigned)HRESULT_FACILITY(h), (unsigned)HRESULT_SEVERITY(h));
    }
    printf("made: %08x %08x %08x\n", (unsigned)MAKE_HRESULT(1, 4, 5), (unsigned)MAKE_HRESULT(0, 4, 0x10000),
           (unsigned)MAKE_HRESULT(2, 0, 0));
    /* QUIRK: IS_ERROR is false for a negative HRESULT and true for the same
       bits unsigned. */
    printf("is error: %d %d, unsigned %d %d\n", IS_ERROR((HRESULT)0x80000000) != 0, IS_ERROR(-1LL) != 0,
           IS_ERROR(0x80000000u) != 0, IS_ERROR(0x7fffffffu) != 0);
    char name[64] = "";
    CFStringGetCString(CFUUIDCreateString(NULL, IUnknownUUID), name, sizeof name, kCFStringEncodingASCII);
    printf("IUnknown %s\n", name);
    printf("table %zu\n", sizeof(IUnknownVTbl));
    return 0;
}
