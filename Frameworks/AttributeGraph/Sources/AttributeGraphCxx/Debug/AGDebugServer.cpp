#include "AttributeGraphCxx/AGDebugServer.h"

#if TARGET_OS_MAC

#include "DebugServer.h"

void AGDebugServerStart(AGDebugServerOptions options) { IAG::DebugServer::start(options); }

void AGDebugServerStop(void) { IAG::DebugServer::stop(); }

void AGDebugServerRun(uint32_t timeout) {
    auto *debug_server = IAG::DebugServer::shared();
    if (!debug_server) {
        return;
    }

    debug_server->run(timeout);
}

CFURLRef AGDebugServerCopyURL(void) {
    auto *debug_server = IAG::DebugServer::shared();
    if (!debug_server) {
        return nullptr;
    }

    return debug_server->copy_url();
}

#endif
