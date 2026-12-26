/* Trees: nodes with a value, a parent, and children in order. See "CFTree"
 * in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_TREE_H
#define _SYSROOT_CF_TREE_H

#include <CoreFoundation/CFBase.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_MUTABLE_TYPE(id) __CFTree;
typedef struct __CFTree *CFTreeRef;

/* A node's value, and how it is kept. */
typedef const void *(*CFTreeRetainCallBack)(const void *info);
typedef void (*CFTreeReleaseCallBack)(const void *info);
typedef CFStringRef (*CFTreeCopyDescriptionCallBack)(const void *info);
typedef struct {
    CFIndex version;
    void *info;
    CFTreeRetainCallBack retain;
    CFTreeReleaseCallBack release;
    CFTreeCopyDescriptionCallBack copyDescription;
} CFTreeContext;

typedef void (*CFTreeApplierFunction)(const void *child, void *context);

/* A node by itself. */
CF_EXPORT CFTypeID CFTreeGetTypeID(void);
CF_EXPORT CFTreeRef CFTreeCreate(CFAllocatorRef allocator, const CFTreeContext *context);
CF_EXPORT void CFTreeGetContext(CFTreeRef tree, CFTreeContext *context);
CF_EXPORT void CFTreeSetContext(CFTreeRef tree, const CFTreeContext *context);

/* Its relatives: NULL where there is none. */
CF_EXPORT CFTreeRef CFTreeGetParent(CFTreeRef tree);
CF_EXPORT CFTreeRef CFTreeFindRoot(CFTreeRef tree);
CF_EXPORT CFTreeRef CFTreeGetNextSibling(CFTreeRef tree);
CF_EXPORT CFTreeRef CFTreeGetFirstChild(CFTreeRef tree);
CF_EXPORT CFIndex CFTreeGetChildCount(CFTreeRef tree);
CF_EXPORT CFTreeRef CFTreeGetChildAtIndex(CFTreeRef tree, CFIndex index);
CF_EXPORT void CFTreeGetChildren(CFTreeRef tree, CFTreeRef *children);
CF_EXPORT void CFTreeApplyFunctionToChildren(CFTreeRef tree, CFTreeApplierFunction CF_NOESCAPE function,
                                             void *context);

/* Changing. A sibling goes right after the node, and Remove takes the node
 * out of its parent. */
CF_EXPORT void CFTreePrependChild(CFTreeRef tree, CFTreeRef child);
CF_EXPORT void CFTreeAppendChild(CFTreeRef tree, CFTreeRef child);
CF_EXPORT void CFTreeInsertSibling(CFTreeRef tree, CFTreeRef sibling);
CF_EXPORT void CFTreeRemove(CFTreeRef tree);
CF_EXPORT void CFTreeRemoveAllChildren(CFTreeRef tree);
CF_EXPORT void CFTreeSortChildren(CFTreeRef tree, CFComparatorFunction comparator, void *context);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
