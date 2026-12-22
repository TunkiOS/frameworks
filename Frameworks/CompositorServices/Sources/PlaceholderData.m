// The constants CompositorServices exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <CompositorServices/CompositorServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ARKit\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Metal\"");

const CFErrorDomain cp_layer_renderer_configuration_error_domain = CFSTR("com.apple.compositor.layer_configuration");
