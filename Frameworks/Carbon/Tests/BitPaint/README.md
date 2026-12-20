# BitPaint Carbon fixture

BitPaint is maintained at https://github.com/steventroughtonsmith/BitPaint.
The fixture pins upstream revision `d19d065f6464e1c54fc3a3f23e0ac47c3ba4c654`.
The source is obtained from its upstream repository at test time.

Its original Carbon Makefile targets i386; the other configurations are
68k and PowerPC. The 64-bit macOS SDK removes 27 of the C calls in the
original Carbon source, and `Scripts/probe-carbon-bitpaint.sh` records and
checks those missing declarations against the current SDK.

| Legacy interfaces | Graphite implementation |
| --- | --- |
| QuickDraw rectangles, patterns, graphics ports and local coordinates | Graphite2D, GraphiteQuickDrawABI |
| Window creation, selection, drag, update bounds and hit testing | GraphiteWindows |
| Menu resources, selection, command keys, menu bar and highlight | GraphiteMenus, GraphiteResources |
| Alerts | GraphiteDialogs, GraphiteResources |
| Classic event polling, cursor state and modifiers | GraphiteEvents |

Additional available SDK calls in the fixture include the Resource/Memory
Manager APIs, Gestalt, TickCount and Apple Event handler registration.
The original i386 application is a [Perry regression fixture](https://github.com/MillerTechnologyPeru/Perry/pull/884). It exercises the legacy Carbon drawing, menu, resource and event-loop interfaces through `perry32`. The native Carbon ABI follows the current 64-bit macOS SDK.
