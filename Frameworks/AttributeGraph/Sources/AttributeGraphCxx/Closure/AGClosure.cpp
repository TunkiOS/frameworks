#include "AttributeGraphCxx/AGClosure.h"

#include "Swift/HeapObject.h"

AGClosureStorage AGRetainClosure(const void *thunk, const void *_Nullable context) {
    const void *retained_context = context ? IAG::swift::retain(context) : nullptr;
    return AGClosureStorage((void *)thunk, retained_context);
}

void AGReleaseClosure(AGClosureStorage closure) {
    if (closure.context) {
        IAG::swift::release(closure.context);
    }
}
