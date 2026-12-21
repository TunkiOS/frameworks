// A stand-in for libimobiledevice and libplist with one device, "MOCKUDID0001",
// that answers the way the real libraries' functions do for the calls the
// framework makes. Property lists are XML text in a box. The service on port 1
// is a file service that knows a few requests; the one on port 2 is the
// notification proxy; installation_proxy lists one application. The test
// script builds it under the libraries' file names, so that it is loaded in
// their place.
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <stdio.h>
#include <arpa/inet.h>

#define UDID "MOCKUDID0001"

typedef struct { char *xml; } Node;
typedef struct { int kind; unsigned char *queue; size_t length; pthread_mutex_t lock; } Service;

static int setCount, removeCount, pairCount, sslCount;
static char lastSet[512], lastPosted[256];

int MockSetCount(void) { return setCount; }
int MockRemoveCount(void) { return removeCount; }
int MockSSLCount(void) { return sslCount; }
const char *MockLastSet(void) { return lastSet; }
const char *MockLastPosted(void) { return lastPosted; }

// MARK: libplist

static Node *makeNode(const char *xml) {
    Node *node = malloc(sizeof(Node));
    node->xml = strdup(xml);
    return node;
}

int plist_to_xml(void *plist, char **xml, uint32_t *length) {
    Node *node = plist;
    *xml = strdup(node->xml);
    *length = (uint32_t)strlen(node->xml);
    return 0;
}

int plist_from_xml(const char *xml, uint32_t length, void **plist) {
    char *copy = strndup(xml, length);
    *plist = makeNode(copy);
    free(copy);
    return 0;
}

void plist_free(void *plist) {
    Node *node = plist;
    if (node) { free(node->xml); free(node); }
}

void plist_mem_free(void *pointer) { free(pointer); }

// MARK: libimobiledevice

typedef void (*EventCallback)(const void *event, void *context);
struct Event { int event; const char *udid; int connection; };
static EventCallback eventCallback;
static void *eventContext;

static void *announce(void *unused) {
    usleep(50000);
    struct Event event = { 1, UDID, 1 };
    eventCallback(&event, eventContext);
    return NULL;
}

int idevice_event_subscribe(EventCallback callback, void *context) {
    eventCallback = callback;
    eventContext = context;
    pthread_t thread;
    pthread_create(&thread, NULL, announce, NULL);
    pthread_detach(thread);
    return 0;
}

int idevice_event_unsubscribe(void) { eventCallback = NULL; return 0; }

int idevice_new_with_options(void **device, const char *udid, int options) {
    if (!udid || strcmp(udid, UDID) != 0) return -3;
    *device = malloc(1);
    return 0;
}

int idevice_free(void *device) { free(device); return 0; }

int lockdownd_client_new(void *device, void **client, const char *label) { *client = malloc(1); return 0; }
int lockdownd_client_new_with_handshake(void *device, void **client, const char *label) { *client = malloc(1); return 0; }
int lockdownd_client_free(void *client) { free(client); return 0; }

#define HEAD "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<plist version=\"1.0\">"
int lockdownd_get_value(void *client, const char *domain, const char *key, void **value) {
    if (key && strcmp(key, "DeviceName") == 0) { *value = makeNode(HEAD "<string>Mock Phone</string></plist>"); return 0; }
    if (!key) { *value = makeNode(HEAD "<dict><key>DeviceName</key><string>Mock Phone</string></dict></plist>"); return 0; }
    return -11;
}

int lockdownd_set_value(void *client, const char *domain, const char *key, void *value) {
    setCount++;
    snprintf(lastSet, sizeof lastSet, "%s/%s=%s", domain ? domain : "", key ? key : "", ((Node *)value)->xml);
    return 0;
}

int lockdownd_remove_value(void *client, const char *domain, const char *key) { removeCount++; return 0; }
int lockdownd_validate_pair(void *client, void *record) { return 0; }
int lockdownd_pair(void *client, void *record) { pairCount++; return 0; }
int lockdownd_unpair(void *client, void *record) { return 0; }

struct Descriptor { uint16_t port; uint8_t ssl; };

int lockdownd_start_service(void *client, const char *name, void **descriptor) {
    struct Descriptor *made = calloc(1, sizeof *made);
    if (strcmp(name, "com.apple.afc") == 0) made->port = 1;
    else if (strcmp(name, "com.apple.mobile.notification_proxy") == 0) { made->port = 2; made->ssl = 1; }
    else { free(made); return -26; }
    *descriptor = made;
    return 0;
}

int lockdownd_start_service_with_escrow_bag(void *client, const char *name, void **descriptor) {
    return lockdownd_start_service(client, name, descriptor);
}

int lockdownd_service_descriptor_free(void *descriptor) { free(descriptor); return 0; }

int service_client_new(void *device, void *descriptor, void **client) {
    Service *service = calloc(1, sizeof *service);
    service->kind = ((struct Descriptor *)descriptor)->port;
    pthread_mutex_init(&service->lock, NULL);
    *client = service;
    return 0;
}

int service_client_free(void *client) {
    Service *service = client;
    free(service->queue);
    free(service);
    return 0;
}

int service_enable_ssl(void *client) { sslCount++; return 0; }

static void queueBytes(Service *service, const void *bytes, size_t count) {
    pthread_mutex_lock(&service->lock);
    service->queue = realloc(service->queue, service->length + count);
    memcpy(service->queue + service->length, bytes, count);
    service->length += count;
    pthread_mutex_unlock(&service->lock);
}

static void queueAFC(Service *service, uint64_t packet, uint64_t code, const void *body, size_t length) {
    uint64_t header[5] = { 0, 40 + length, 40 + length, packet, code };
    memcpy(header, "CFA6LPAA", 8);
    queueBytes(service, header, 40);
    if (length) queueBytes(service, body, length);
}

static void handleAFC(Service *service, const unsigned char *data, uint32_t size) {
    if (size < 40) return;
    uint64_t packet, operation;
    memcpy(&packet, data + 24, 8);
    memcpy(&operation, data + 32, 8);
    static const char directory[] = ".\0..\0a.txt";
    static const char info[] = "st_size\0" "42\0" "st_ifmt\0" "S_IFREG";
    uint64_t zero = 0, handle = 5;
    switch (operation) {
    case 0x03: queueAFC(service, packet, 2, directory, sizeof directory); break;
    case 0x0A: queueAFC(service, packet, 2, info, sizeof info); break;
    case 0x0D: queueAFC(service, packet, 0x0E, &handle, 8); break;
    case 0x08: { uint64_t missing = 8; queueAFC(service, packet, 1, &missing, 8); break; }
    case 0x0F: queueAFC(service, packet, 2, "hello", 5); break;
    default: queueAFC(service, packet, 1, &zero, 8); break;
    }
}

static void handleProxy(Service *service, const unsigned char *data, uint32_t size) {
    if (size < 5) return;
    char *text = strndup((const char *)data + 4, size - 4);
    char *name = strstr(text, "<key>Name</key>");
    char value[256] = "";
    if (name && (name = strstr(name, "<string>"))) {
        name += 8;
        char *end = strstr(name, "</string>");
        if (end) snprintf(value, sizeof value, "%.*s", (int)(end - name), name);
    }
    if (strstr(text, "ObserveNotification")) {
        char body[1024];
        int length = snprintf(body, sizeof body, HEAD "<dict><key>Command</key><string>RelayNotification</string><key>Name</key><string>%s</string></dict></plist>", value);
        uint32_t big = htonl((uint32_t)length);
        queueBytes(service, &big, 4);
        queueBytes(service, body, length);
    } else if (strstr(text, "PostNotification")) {
        snprintf(lastPosted, sizeof lastPosted, "%s", value);
    }
    free(text);
}

int service_send(void *client, const char *data, uint32_t size, uint32_t *sent) {
    Service *service = client;
    if (service->kind == 1) handleAFC(service, (const unsigned char *)data, size);
    else handleProxy(service, (const unsigned char *)data, size);
    *sent = size;
    return 0;
}

int service_receive_with_timeout(void *client, char *data, uint32_t size, uint32_t *received, unsigned int timeout) {
    Service *service = client;
    pthread_mutex_lock(&service->lock);
    if (service->length == 0) {
        pthread_mutex_unlock(&service->lock);
        usleep((timeout < 50 ? timeout : 50) * 1000);
        pthread_mutex_lock(&service->lock);
        if (service->length == 0) { pthread_mutex_unlock(&service->lock); return -7; }
    }
    size_t count = service->length < size ? service->length : size;
    memcpy(data, service->queue, count);
    memmove(service->queue, service->queue + count, service->length - count);
    service->length -= count;
    pthread_mutex_unlock(&service->lock);
    *received = (uint32_t)count;
    return 0;
}

// MARK: installation_proxy

int instproxy_client_start_service(void *device, void **client, const char *label) { *client = malloc(1); return 0; }
int instproxy_client_free(void *client) { free(client); return 0; }

int instproxy_browse(void *client, void *options, void **result) {
    *result = makeNode(HEAD "<array><dict><key>CFBundleIdentifier</key><string>com.example.app</string>"
                       "<key>CFBundleName</key><string>Example</string></dict></array></plist>");
    return 0;
}
