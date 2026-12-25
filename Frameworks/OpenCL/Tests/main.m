// Tests of OpenCL through its public functions. With -DSYSTEM the part that needs no device runs against the system's,
// which is how the errors for objects that aren't any were found (macOS 27.0).
#import <Foundation/Foundation.h>
#import <OpenCL/opencl.h>
#import <OpenCL/gcl_priv.h>

static int checks, failures;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAILED line %d: %s\n", __LINE__, #condition); } } while (0)
/// Checks that a call makes nothing and gives an error.
#define REFUSES(code, ...) do { cl_int error = 1; CHECK((__VA_ARGS__) == NULL); CHECK(error == (code)); } while (0)

static void TestMissingObjects(void) {
    CHECK(clGetPlatformIDs(0, NULL, NULL) == CL_INVALID_VALUE);
    cl_platform_id platform = NULL;
    CHECK(clGetPlatformIDs(0, &platform, NULL) == CL_INVALID_VALUE);
    CHECK(clGetDeviceIDs(NULL, 0, 0, NULL, NULL) == CL_INVALID_VALUE);
    CHECK(clGetDeviceInfo(NULL, 0, 0, NULL, NULL) == CL_INVALID_DEVICE);
    CHECK(clCreateSubDevices(NULL, NULL, 0, NULL, NULL) == CL_DEVICE_PARTITION_FAILED);
    CHECK(clRetainDevice(NULL) == CL_SUCCESS && clReleaseDevice(NULL) == CL_SUCCESS);
    CHECK(clUnloadCompiler() == CL_SUCCESS && clUnloadPlatformCompiler(NULL) == CL_SUCCESS);

    REFUSES(CL_INVALID_DEVICE, clCreateContext(NULL, 0, NULL, NULL, NULL, &error));
    REFUSES(CL_INVALID_VALUE, clCreateContextFromType(NULL, 0, NULL, NULL, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateBuffer(NULL, 0, 0, NULL, &error));
    REFUSES(CL_INVALID_MEM_OBJECT, clCreateSubBuffer(NULL, 0, 0, NULL, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateImage(NULL, 0, NULL, NULL, NULL, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateSampler(NULL, 0, 0, 0, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateFromGLBuffer(NULL, 0, 0, &error));
    REFUSES(CL_INVALID_VALUE, clCreateFromGLTexture(NULL, 0, 0, 0, 0, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateProgramWithSource(NULL, 0, NULL, NULL, &error));
    REFUSES(CL_INVALID_PROGRAM, clCreateKernel(NULL, NULL, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateUserEvent(NULL, &error));
    REFUSES(CL_INVALID_CONTEXT, clCreateCommandQueueWithPropertiesAPPLE(NULL, NULL, NULL, &error));
    REFUSES(CL_INVALID_COMMAND_QUEUE, clEnqueueMapBuffer(NULL, NULL, 0, 0, 0, 0, 0, NULL, NULL, &error));
    // The place for the error may be missing.
    CHECK(clCreateBuffer(NULL, 0, 0, NULL, NULL) == NULL);

    CHECK(clRetainContext(NULL) == CL_INVALID_CONTEXT && clReleaseContext(NULL) == CL_INVALID_CONTEXT);
    CHECK(clRetainMemObject(NULL) == CL_INVALID_MEM_OBJECT && clReleaseMemObject(NULL) == CL_INVALID_MEM_OBJECT);
    CHECK(clRetainSampler(NULL) == CL_INVALID_SAMPLER && clReleaseSampler(NULL) == CL_INVALID_SAMPLER);
    CHECK(clRetainProgram(NULL) == CL_SUCCESS && clReleaseProgram(NULL) == CL_SUCCESS);
    CHECK(clRetainKernel(NULL) == CL_INVALID_KERNEL && clReleaseKernel(NULL) == CL_INVALID_KERNEL);
    CHECK(clRetainEvent(NULL) == CL_INVALID_EVENT && clReleaseEvent(NULL) == CL_INVALID_EVENT);
    CHECK(clRetainCommandQueue(NULL) == CL_INVALID_COMMAND_QUEUE && clReleaseCommandQueue(NULL) == CL_INVALID_COMMAND_QUEUE);
    CHECK(clBuildProgram(NULL, 0, NULL, NULL, NULL, NULL) == CL_INVALID_PROGRAM);
    CHECK(clSetKernelArg(NULL, 0, 0, NULL) == CL_INVALID_KERNEL);
    CHECK(clFlush(NULL) == CL_INVALID_COMMAND_QUEUE && clFinish(NULL) == CL_INVALID_COMMAND_QUEUE);
    CHECK(clEnqueueNDRangeKernel(NULL, NULL, 0, NULL, NULL, NULL, 0, NULL, NULL) == CL_INVALID_KERNEL);
    CHECK(clEnqueueReadBuffer(NULL, NULL, 0, 0, 0, NULL, 0, NULL, NULL) == CL_INVALID_COMMAND_QUEUE);
    CHECK(clWaitForEvents(1, NULL) == CL_INVALID_VALUE);
    cl_event event = NULL;
    CHECK(clWaitForEvents(1, &event) == CL_INVALID_EVENT);

    // Results are left alone.
    size_t size = 77;
    int value = 5;
    CHECK(clGetContextInfo(NULL, CL_CONTEXT_DEVICES, sizeof value, &value, &size) == CL_INVALID_CONTEXT);
    CHECK(size == 77 && value == 5);
    event = (cl_event)5;
    CHECK(clEnqueueMarker(NULL, &event) == CL_INVALID_COMMAND_QUEUE);
    CHECK(event == (cl_event)5);

    CHECK(clGetExtensionFunctionAddress("clSetMemObjectDestructorAPPLE") != NULL);
    CHECK(clGetExtensionFunctionAddress("clCreateContext") == NULL);
    CHECK(clGetExtensionFunctionAddress("nope") == NULL);
    CHECK(clGetExtensionFunctionAddress(NULL) == NULL);
    CHECK(gcl_get_context() == NULL);
}

#ifndef SYSTEM
/// A Mac without a device, which the one the tests run on is not.
static void TestNoDevice(void) {
    cl_uint count = 9;
    cl_platform_id platform = NULL;
    cl_device_id device = NULL;
    CHECK(clGetPlatformIDs(1, &platform, &count) == -1001 && count == 0 && platform == NULL);
    count = 9;
    CHECK(clGetDeviceIDs(NULL, CL_DEVICE_TYPE_ALL, 1, &device, &count) == CL_DEVICE_NOT_FOUND && count == 0 && device == NULL);
    CHECK(clGetPlatformInfo(NULL, CL_PLATFORM_NAME, 0, NULL, NULL) == CL_INVALID_PLATFORM);
    REFUSES(CL_DEVICE_NOT_FOUND, clCreateContextFromType(NULL, CL_DEVICE_TYPE_GPU, NULL, NULL, &error));
    CHECK(clSetKernelArgsListAPPLE(NULL, 1, sizeof count, &count) == CL_INVALID_KERNEL);

    CHECK(gcl_create_dispatch_queue(CL_DEVICE_TYPE_GPU, NULL) == NULL);
    CHECK(gcl_malloc(64, NULL, 0) == NULL);
    unsigned int formats = 9;
    cl_image_format format;
    gcl_get_supported_image_formats(device, CL_IMAGE_2D, 1, &format, &formats);
    CHECK(formats == 0);
    gclRegisterBlockKernelMap(NULL);
    kargs_struct arguments = {(void *)1, (void *)1, (void *)1};
    gclCreateArgsAPPLE(NULL, &arguments);
    CHECK(arguments.arg_flags == NULL && arguments.arg_sizes == NULL && arguments.arg_values == NULL);
    CHECK(gclExecKernelAPPLE(NULL, NULL, &arguments) == CL_INVALID_KERNEL);
}

static void TestHostMemory(void) {
    char source[17] = "abcdefghijklmnop", target[17] = "................";
    size_t targetOrigin[3] = {1, 1, 0}, sourceOrigin[3] = {2, 0, 0}, region[3] = {2, 2, 1};
    gcl_memcpy_rect(target, source, targetOrigin, sourceOrigin, region, 4, 0, 4, 0);
    CHECK(strcmp(target, ".....cd..gh.....") == 0);
    gcl_memcpy(target, source, 4);
    CHECK(strcmp(target, "abcd.cd..gh.....") == 0);
    cl_timer timer = gcl_start_timer();
    usleep(20000);
    double seconds = gcl_stop_timer(timer);
    CHECK(seconds >= 0.02 && seconds < 5);
}

/// What a block writes to the standard error.
static NSString *Written(void (^block)(void)) {
    int old = dup(STDERR_FILENO), ends[2];
    pipe(ends);
    dup2(ends[1], STDERR_FILENO);
    close(ends[1]);
    block();
    fflush(stderr);
    dup2(old, STDERR_FILENO);
    close(old);
    char text[1024];
    ssize_t length = read(ends[0], text, sizeof text);
    close(ends[0]);
    return [[NSString alloc] initWithBytes:text length:MAX(length, 0) encoding:NSUTF8StringEncoding];
}

static void TestLogging(void) {
    CHECK([Written(^{ clLogMessagesToStderrAPPLE("a message", NULL, 0, NULL); }) isEqual:@"a message\n"]);
    CHECK([Written(^{ gcl_log_error("unheard"); }) isEqual:@""]);
    setenv("CL_LOG_ERRORS", "stderr", 1);
    CHECK([Written(^{ gcl_log_warning("%s %d", "number", 3); }) isEqual:@"OpenCL warning: number 3\n"]);
    CHECK([Written(^{ gcl_log_cl_error(CL_INVALID_VALUE, "%d", 4); }) isEqual:@"OpenCL error: 4 (CL_INVALID_VALUE)\n"]);
    unsetenv("CL_LOG_ERRORS");
}
#endif

int main(void) {
    @autoreleasepool {
        TestMissingObjects();
#ifndef SYSTEM
        TestNoDevice();
        TestHostMemory();
        TestLogging();
#endif
        printf("%d checks, %d failures\n", checks, failures);
    }
    return failures != 0;
}
