# vmnet

The public C and Objective-C interface of vmnet for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 32 functions (`Sources/Placeholders.m`).
- 23 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `vmnet_allocate_mac_address_key`, `vmnet_enable_checksum_offload_key`, `vmnet_enable_isolation_key`, `vmnet_enable_tso_key`, `vmnet_enable_virtio_header_key`, `vmnet_end_address_key`, `vmnet_estimated_packets_available_key`, `vmnet_host_ip_address_key`, `vmnet_host_ipv6_address_key`, `vmnet_host_subnet_mask_key`, `vmnet_interface_id_key`, `vmnet_mac_address_key` and 11 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh vmnet .build/scaffolds/vmnet
Scripts/check-scaffold.py vmnet
```
