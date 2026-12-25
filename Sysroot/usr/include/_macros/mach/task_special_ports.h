/* Function-like macros of <mach/task_special_ports.h>: getters and setters
 * for a task's special ports. */
#ifndef _SYSROOT_MACROS_MACH_TASK_SPECIAL_PORTS_H_
#define _SYSROOT_MACROS_MACH_TASK_SPECIAL_PORTS_H_

/* Each reads or replaces one of a task's special ports. */
#define task_get_kernel_port(task, port) \
    task_get_special_port((task), TASK_KERNEL_PORT, (port))
#define task_set_kernel_port(task, port) \
    task_set_special_port((task), TASK_KERNEL_PORT, (port))
#define task_get_host_port(task, port) \
    task_get_special_port((task), TASK_HOST_PORT, (port))
#define task_set_host_port(task, port) \
    task_set_special_port((task), TASK_HOST_PORT, (port))
#define task_get_bootstrap_port(task, port) \
    task_get_special_port((task), TASK_BOOTSTRAP_PORT, (port))
#define task_set_bootstrap_port(task, port) \
    task_set_special_port((task), TASK_BOOTSTRAP_PORT, (port))
#define task_get_task_access_port(task, port) \
    task_get_special_port((task), TASK_ACCESS_PORT, (port))
#define task_set_task_access_port(task, port) \
    task_set_special_port((task), TASK_ACCESS_PORT, (port))
#define task_get_debug_control_port(task, port) \
    task_get_special_port((task), TASK_DEBUG_CONTROL_PORT, (port))
#define task_set_task_debug_control_port(task, port) \
    task_set_special_port((task), TASK_DEBUG_CONTROL_PORT, (port))

#endif
