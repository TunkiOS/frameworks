/* The kernel's objects as Mach calls name them. Each type is a port; a
 * program holds the right to one, and what it can do depends on which. */
#ifndef _SYSROOT_MACH_MACH_TYPES_H
#define _SYSROOT_MACH_MACH_TYPES_H

#include <mach/clock_types.h>
#include <mach/machine.h>
#include <mach/message.h>
#include <mach/vm_inherit.h>
#include <mach/vm_prot.h>
#include <uuid/uuid.h>

/* The machine, a clock and a task's names for ports. */
typedef mach_port_t host_t;
typedef mach_port_t clock_serv_t;
typedef mach_port_t ipc_space_t;
typedef mach_port_t ipc_space_read_t;

/* A task: to control, to read, to inspect, or only to name. */
typedef mach_port_t task_t;
typedef mach_port_t task_read_t;
typedef mach_port_t task_inspect_t;
typedef mach_port_t task_name_t;
typedef mach_port_t task_id_token_t;
typedef task_t task_port_t;
typedef task_t *task_array_t;

/* A thread, likewise. */
typedef mach_port_t thread_t;
typedef mach_port_t thread_act_t;
typedef mach_port_t thread_read_t;
typedef mach_port_t thread_inspect_t;
typedef thread_t thread_port_t;
typedef thread_act_t *thread_act_array_t;

/* A task's address space, and memory that can be mapped into one. */
typedef mach_port_t vm_map_t;
typedef mach_port_t vm_map_read_t;
typedef mach_port_t mem_entry_name_port_t;
typedef unsigned long long memory_object_offset_t;
typedef unsigned long long memory_object_size_t;

/* The accounts task_create() once charged a task to. */
typedef mach_port_t ledger_t;
typedef ledger_t *ledger_array_t;

#endif
