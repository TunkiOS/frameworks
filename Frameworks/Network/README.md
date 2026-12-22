# Network

The public C and Objective-C interface of Network for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 32 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 434 functions (`Sources/Placeholders.m`).
- 12 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `NW_CONNECTION_SEND_TYPE_DECL`, `NW_CONTENT_CONTEXT_TYPE_DECL`, `NW_ENUM`, `NW_OBJECT_DECL`, `NW_OBJECT_DECL_SUBCLASS`, `NW_OPTIONS`, `NW_PARAMETERS_CONFIGURE_PROTOCOL_TYPE_DECL`, `NW_PRIVACY_CONTEXT_TYPE_DECL`, `NW_SENDABLE_OBJECT_DECL`, `__NW_ANON_ENUM`, `__NW_ENUM_GET_MACRO`, `__NW_NAMED_ENUM` and 2 more.
- Constants whose value could not be read here: `_nw_connection_send_idempotent_content`, `_nw_content_context_default_message`, `_nw_content_context_default_stream`, `_nw_content_context_final_send`, `_nw_parameters_configure_protocol_default_configuration`, `_nw_parameters_configure_protocol_disable`, `_nw_privacy_context_default_context`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Network .build/scaffolds/Network
Scripts/check-scaffold.py Network
```
