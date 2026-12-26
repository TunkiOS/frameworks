/* The interfaces of plug-ins: COM's status codes, and the three functions
 * that every interface starts with. See "Plug-ins" in Apple's documentation
 * and "Component Object Model" in Microsoft's.
 *
 * <CoreFoundation/CoreFoundation.h> does not include this one. */
#ifndef _SYSROOT_CF_PLUGINCOM_H
#define _SYSROOT_CF_PLUGINCOM_H

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFPlugIn.h>
#include <CoreFoundation/CFUUID.h>

/* A status: the highest bit is set on failure, the 13 above the lower half
 * say whose it is, and the lower half is the code. */
typedef SInt32 HRESULT;
#define SEVERITY_SUCCESS 0
#define SEVERITY_ERROR 1
#define SUCCEEDED(status) (0 <= (HRESULT)(status))
#define FAILED(status) (0 > (HRESULT)(status))
#define HRESULT_CODE(status) (0xFFFF & (status))
#define HRESULT_FACILITY(status) (0x1FFF & ((status) >> 16))
#define HRESULT_SEVERITY(status) (1 & ((status) >> 31))
#define MAKE_HRESULT(severity, facility, code) \
    ((HRESULT)((UInt32)(severity) << 31 | (UInt32)(facility) << 16 | (UInt32)(code)))
/* QUIRK: this is false for a negative HRESULT, whose sign the shift keeps,
 * and true for the same bits unsigned. Observed with a program that prints
 * it for both, on macOS 27. FAILED is what tells errors. */
#define IS_ERROR(status) (((status) >> 31) == SEVERITY_ERROR)

/* The common ones. */
#define S_OK ((HRESULT)0x00000000)
#define S_FALSE ((HRESULT)0x00000001)
#define E_UNEXPECTED ((HRESULT)0x8000FFFF)
#define E_NOTIMPL ((HRESULT)0x80000001)
#define E_OUTOFMEMORY ((HRESULT)0x80000002)
#define E_INVALIDARG ((HRESULT)0x80000003)
#define E_NOINTERFACE ((HRESULT)0x80000004)
#define E_POINTER ((HRESULT)0x80000005)
#define E_HANDLE ((HRESULT)0x80000006)
#define E_ABORT ((HRESULT)0x80000007)
#define E_FAIL ((HRESULT)0x80000008)
#define E_ACCESSDENIED ((HRESULT)0x80000009)

/* COM's names for types, and for a calling convention, which here is C's. */
typedef UInt32 ULONG;
typedef void *LPVOID;
typedef CFUUIDBytes REFIID;
#define STDMETHODCALLTYPE

/* The interface that all others extend, and its identifier. */
#define IUnknownUUID \
    CFUUIDGetConstantUUIDWithBytes(NULL, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, \
                                   0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46)

/* The first members of every interface's structure, for C: a place that C++
 * puts something in, a way to another interface of the same object, and the
 * object's count of references. */
#define IUNKNOWN_C_GUTS \
    void *_reserved; \
    HRESULT (STDMETHODCALLTYPE *QueryInterface)(void *self, REFIID identifier, LPVOID *interface); \
    ULONG (STDMETHODCALLTYPE *AddRef)(void *self); \
    ULONG (STDMETHODCALLTYPE *Release)(void *self)

typedef struct IUnknownVTbl {
    IUNKNOWN_C_GUTS;
} IUnknownVTbl;

/* The same for C++, as a class. */
#ifdef __cplusplus
class IUnknown {
public:
    virtual HRESULT STDMETHODCALLTYPE QueryInterface(REFIID identifier, LPVOID *interface) = 0;
    virtual ULONG STDMETHODCALLTYPE AddRef(void) = 0;
    virtual ULONG STDMETHODCALLTYPE Release(void) = 0;
};
#endif

#endif
