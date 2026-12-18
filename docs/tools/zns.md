---
id: zns
title: Linux Tools for ZNS
sidebar_label: ZNS Tools
---

# ZNS Tools

Zoned namespace support was added to the Linux kernel in version 5.9.
Kernels up to version 5.14 bound a zoned namespace only if it implemented
the "Zone Append" command; since kernel 5.15, a namespace that lacks zone
append support binds but is forced to read-only mode.

## nvme-cli

Open source tooling for zns is provided by <a
href="https://github.com/linux-nvme/nvme-cli" target="_blank">nvme-cli</a>
(version 1.12 and later).  The *zns* commands and their output changed
considerably across the 2.x and 3.x releases, so the examples on this page
follow nvme-cli 3.3, the current stable release at the time of writing. We
recommend that you use the latest version.

The ZNS-specific commands all use the *zns* command line prefix. See more *zns* 
commands by running the *zns help* command:

```plaintext
# nvme zns help
nvme-3.3
usage: nvme zns <command> [<device>] [<args>]

Send NVMe Admin and I/O commands, manage NVMe devices, and configure
NVMe-oF fabrics connections.

'<device>' is one of:
  - an NVMe controller device (ex: /dev/nvme0)
  - an NVMe namespace device (ex: /dev/nvme0n1)
  - a mctp address (ex: mctp:<net>,<eid>[:ctrl-id])

Zoned Namespace Command Set

The following are all implemented sub-commands:
  list                List all NVMe devices with Zoned Namespace Command Set support
  id-ctrl             Send NVMe Identify Zoned Namespace Controller, display structure
  id-ns               Send NVMe Identify Zoned Namespace Namespace, display structure
  report-zones        Report zones associated to a Zoned Namespace
  reset-zone          Reset one or more zones
  close-zone          Close one or more zones
  finish-zone         Finish one or more zones
  open-zone           Open one or more zones
  offline-zone        Offline one or more zones
  set-zone-desc       Attach zone descriptor extension data to a zone
  zrwa-flush-zone     Flush LBAs associated with a ZRWA to a zone.
  changed-zone-list   Retrieve the changed zone list log
  zone-mgmt-recv      Send the zone management receive command
  zone-mgmt-send      Send the zone management send command
  zone-append         Append data and metadata (if applicable) to a zone
```

### Identify ZNS Controller

The Zone Append Size Limit (ZASL) field of the command set's Identify
Controller structure encodes the maximum command size for a Zone Append
command. The example below returns '5', which corresponds to 128k bytes
(the maximum size that can be appended in this example):

```plaintext
# nvme zns id-ctrl /dev/nvme1n1
NVMe ZNS Identify Controller:
zasl    : 5
```

### Identify ZNS Namespace

Information specific to a Zoned Namespace can be found in this command set's
Identify Namespace.

```plaintext
# nvme zns id-ns /dev/nvme1n1
ZNS Command Set Identify Namespace:
zoc     : 0
ozcs    : 1
mar     : 0xffffffff
mor     : 0xffffffff
rrl     : 0
frl     : 0
rrl1    : 0
rrl2    : 0
rrl3    : 0
frl1    : 0
frl2    : 0
frl3    : 0
numzrwa : 0x0
zrwafg  : 0
zrwasz  : 0
zrwacap : 0
lbafe  0: zsze:0x100000 zdes:0 (in use)
```

Find more detailed information with the `-v` (*--verbose*) option (nvme-cli
2.x used `-H`/*--human-readable* for this, which now only prints a deprecation
warning and behaves like `-v`):

```plaintext
# nvme zns id-ns /dev/nvme1n1 -v
ZNS Command Set Identify Namespace:
zoc     : 0   Zone Operation Characteristics
  [1:1] : 0     Zone Active Excursions: No
  [0:0] : 0     Variable Zone Capacity: No

ozcs    : 1   Optional Zoned Command Support
  [0:0] : 0x1   Read Across Zone Boundaries: Yes
  [1:1] : 0x0   Zone Random Write Area: No

mar     : No Active Resource Limit
mor     : No Open Resource Limit
rrl     : Not Reported
frl     : Not Reported
rrl1    : Not Reported
rrl2    : Not Reported
rrl3    : Not Reported
frl1    : Not Reported
frl2    : Not Reported
frl3    : Not Reported
numzrwa : 0x0
zrwafg  : 0
zrwasz  : 0
zrwacap : 0   Zone Random Write Area Capability
  [0:0] : 0x0   Explicit ZRWA Flush Operations: No

LBA Format Extension  0 : Zone Size: 0x100000 LBAs - Zone Descriptor Extension Size: 0 bytes (in use)
```

If you want to process the output with another script, you can request a more
computer-friendly json format by using the '-o json' option:

```plaintext
# nvme zns id-ns /dev/nvme1n1  -o json
{
  "zoc" : 0,
  "ozcs" : 1,
  "mar" : 4294967295,
  "mor" : 4294967295,
  "rrl" : 0,
  "frl" : 0,
  "rrl1" : 0,
  "rrl2" : 0,
  "rrl3" : 0,
  "frl1" : 0,
  "frl2" : 0,
  "frl3" : 0,
  "numzrwa" : 0,
  "zrwafg" : 0,
  "zrwasz" : 0,
  "zrwacap" : 0,
  "lbafe" : [
    {
      "zsze" : 1048576,
      "zdes" : 0
    }
  ]
}
```

### Reporting Zones

The 'report-zones' command provides information on individual zones, including
their current zone state and write pointer. The example output below is
decoded: run the command without `-v` and the *State* and *Type* columns hold
numbers, and an extra *AttrsInfo* column follows *Attrs*. The following example
retreives the first 10 zone descriptors:

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 10
nr_zones: 373
SLBA: 0x0        WP: 0x2000     Cap: 0x100000   State: IMP_OPENED   Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x200000   WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x300000   WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x400000   WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x500000   WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x600000   WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x700000   WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x800000   WP: 0x8c1000   Cap: 0x100000   State: IMP_OPENED   Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x900000   WP: 0x900000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```

### Resetting a Zone

To reset the write pointer and return a zone to the EMPTY state, use the
'zone-reset' command. The following example resets all zones (the '-a'
option means "all zones") (WARNING: this effectively deletes the zone's data).

```plaintext
# nvme zns reset-zone /dev/nvme1n1 -a
```
:::note
Since nvme-cli 3.0, the zone management commands and *zone-append* are
silent on success and print nothing without an error. Pass `-v`
(*--verbose*) to see the confirmation message, which changed shape as well:
`nvme zns reset-zone /dev/nvme1n1 -a -v` prints
`zns-reset-zone: Success, action:4 zone:0 all:1 zcapc:0 nsid:1`.
:::

'report-zones' now shows that all the zones have been reset to the empty state:

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 10
nr_zones: 373
SLBA: 0x0        WP: 0x0        Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x200000   WP: 0x200000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x300000   WP: 0x300000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x400000   WP: 0x400000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x500000   WP: 0x500000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x600000   WP: 0x600000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x700000   WP: 0x700000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x800000   WP: 0x800000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x900000   WP: 0x900000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```

### Opening a Zone

Explicitly opening a zone makes it ready for immediate write access and
consumes an Open Resource. Run this command to open the first zone:

```plaintext
# nvme zns open-zone /dev/nvme1n1
```

Verify its current state:

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 2
nr_zones: 373
SLBA: 0x0        WP: 0x0        Cap: 0x100000   State: EXP_OPENED   Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```

### Closing a Zone

Closing the zone releases the open resource and can be done on both explicitly
open zones and implicitly open zones. Run this command to close the first zone:

```plaintext
# nvme zns close-zone /dev/nvme1n1
```

Verify its current state:

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 2
nr_zones: 373
SLBA: 0x0        WP: 0x0        Cap: 0x100000   State: CLOSED       Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```

### Finishing a Zone

Finishing a zone sets its state to 'full'. Run this command to finish the first
zone:

```plaintext
# nvme zns finish-zone /dev/nvme1n1
```

Verify its current state:

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 2
nr_zones: 373
SLBA: 0x0        WP: 0xffffffffffffffff Cap: 0x100000   State: FULL         Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```

### Offlining a Zone

Offlining a zone makes the zone inaccessible. The data on the offlined zone
will no longer be accessible, and writes to the zone will not be possible until
the zone is reset. Run this command to offline the first zone:

```plaintext
# nvme zns offline-zone /dev/nvme1n1
```

Verify its current state:

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 2
nr_zones: 373
SLBA: 0x0        WP: 0          Cap: 0x100000   State: OFFLINE      Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```

### Zone Append

You can append data to specific zones. In this method, you specify only which zone to append data to. The device returns the LBA where it stored the data. Since nvme-cli 3.0, that LBA is printed only with `-v` (*--verbose*); without it, a successful append is silent. Below are some examples:

Append "hello world" to the first zone block (512 bytes in this example):

```plaintext
# echo "hello world" | nvme zns zone-append /dev/nvme1n1 -z 512
```

Read the data back from LBA 0 to verify that it saved our data:

```plaintext
# nvme read /dev/nvme1n1 -z 512
hello world
```

Append more data and verify its contents:

```plaintext
# echo "goodbye world" | nvme zns zone-append /dev/nvme1n1 -z 512

# nvme read /dev/nvme1n1 -z 512 -s 1
goodbye world
```

Because two blocks have been appended to zone 0, we can check the current
"report-zones" output to verify the current write pointer: 

```plaintext
# nvme zns report-zones /dev/nvme1n1 -d 2
nr_zones: 373
SLBA: 0x0        WP: 0x2        Cap: 0x100000   State: IMP_OPENED   Type: SEQWRITE_REQ   Attrs: 0x0
SLBA: 0x100000   WP: 0x100000   Cap: 0x100000   State: EMPTY        Type: SEQWRITE_REQ   Attrs: 0x0
```
