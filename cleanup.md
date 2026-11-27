# Storage cleanup

Completed November 27, 2026 in the dedicated Tart home:

```text
/Users/advegaf/Documents/Codex/2026-10-11/i-x20/work/respondus-lab/vm/state
```

All entries were stopped before deletion. Removed with Tart 2.40.1's targeted delete command:

- `respondus-lab-pretest`
- `respondus-lab-ready`
- `ghcr.io/cirruslabs/macos-sonoma-vanilla@sha256:7ea0d508380b63f13c94ee72cd22ca3dd9ec5cdf4a5ae14b2ae2ce6a6603fba6`

The command exited 0. A subsequent `tart list` returned only `respondus-lab`, stopped. Its configuration remained 6 CPUs, 10240 MB RAM, 50 GB logical disk, and 1024x768 configured display. The original launcher was left intact.

`df -k` available capacity increased from 32,506,808 KiB to 39,653,512 KiB, a gain of about 6.8 GiB. This is a host-wide before/after observation, not an isolated accounting of every disk block. APFS copy-on-write sharing explains why the reclaimed space is smaller than the deleted VMs' apparent sizes.

No unrelated Tart homes, other apps, host Respondus installation, working VM data, or research evidence were deleted. The old snapshots are no longer available. A fresh environment can be rebuilt using the pinned image and installation steps in the README. No exact export of the working VM was created.
