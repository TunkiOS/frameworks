#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFTREE__ 1

#include <CoreFoundation/CFBase.h>

typedef const void *(*CFTreeRetainCallBack)(const void *);
typedef void (*CFTreeReleaseCallBack)(const void *);
typedef CFStringRef (*CFTreeCopyDescriptionCallBack)(const void *);

typedef struct {
    CFIndex version;
    void *info;
    CFTreeRetainCallBack retain;
    CFTreeReleaseCallBack release;
    CFTreeCopyDescriptionCallBack copyDescription;
} CFTreeContext;
typedef void (*CFTreeApplierFunction)(const void *, void *);

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge_mutable(id))) __CFTree;
typedef struct __CFTree *CFTreeRef;
extern CFTypeID CFTreeGetTypeID(void);
extern CFTreeRef CFTreeCreate(CFAllocatorRef allocator, const CFTreeContext *context);
extern CFTreeRef CFTreeGetParent(CFTreeRef tree);
extern CFTreeRef CFTreeGetNextSibling(CFTreeRef tree);
extern CFTreeRef CFTreeGetFirstChild(CFTreeRef tree);
extern void CFTreeGetContext(CFTreeRef tree, CFTreeContext *context);
extern CFIndex CFTreeGetChildCount(CFTreeRef tree);
extern CFTreeRef CFTreeGetChildAtIndex(CFTreeRef tree, CFIndex idx);
extern void CFTreeGetChildren(CFTreeRef tree, CFTreeRef *children);
extern void CFTreeApplyFunctionToChildren(CFTreeRef tree, __attribute__((noescape)) CFTreeApplierFunction applier, void *context);
extern CFTreeRef CFTreeFindRoot(CFTreeRef tree);
extern void CFTreeSetContext(CFTreeRef tree, const CFTreeContext *context);
extern void CFTreePrependChild(CFTreeRef tree, CFTreeRef newChild);
extern void CFTreeAppendChild(CFTreeRef tree, CFTreeRef newChild);
extern void CFTreeInsertSibling(CFTreeRef tree, CFTreeRef newSibling);
extern void CFTreeRemove(CFTreeRef tree);
extern void CFTreeRemoveAllChildren(CFTreeRef tree);
extern void CFTreeSortChildren(CFTreeRef tree, CFComparatorFunction comparator, void *context);

#ifdef __cplusplus
}
#endif
