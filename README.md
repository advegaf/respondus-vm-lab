# Respondus VM lab

Rebuild the macOS VM opened by the original `2026-10-11/i-x20/Open Respondus VM.command` launcher. The tested configuration is Tart 2.40.1, macOS Sonoma 14.8.7 (23J520), Rosetta, 6 virtual CPUs, 10 GiB RAM, a 50 GB logical disk, and the locally installed Respondus app plus its required installation configuration.

The launcher gives the guest internet through Tart's default NAT. It disables clipboard, audio, and USB accessory forwarding. It shares no host folders. It does not give the guest unrestricted host access.

Respondus reached startup warnings during controlled tests. The user subsequently reported reaching a demo exam, with slow scrolling. Full exam compatibility and reliability were not verified. Respondus restricts detected virtual machines. This recipe does not modify Respondus or conceal virtualization.

## Open the existing setup on this Mac

In Finder, use Go > Go to Folder and enter:

```text
/Users/advegaf/Documents/Codex/2026-10-11/i-x20
```

Double-click `Open Respondus VM.command`. The repo also includes `Open Existing Respondus VM.command`, an exact copy of that original launcher for this Mac. Keep its Terminal window open. Launching it yourself from Finder gives the VM a terminal independent of ChatGPT. Do not run it through ChatGPT's terminal if you want to quit ChatGPT afterward. The earlier ChatGPT-launched VM stopped when ChatGPT quit. The independent Finder launch still needs a quit-ChatGPT survival check.

The original file contains:

```sh
#!/bin/zsh
export TART_HOME='/Users/advegaf/Documents/Codex/2026-10-11/i-x20/work/respondus-lab/vm/state'
export TART_NO_AUTO_PRUNE=1
exec '/Users/advegaf/Documents/Codex/2026-10-11/i-x20/work/respondus-lab/vm/tools/tart.app/Contents/MacOS/tart' run respondus-lab --no-clipboard --no-audio --no-usb-accessories
```

Guest login: username `admin`, password `admin`. These are public credentials from the base image. They are not host or institutional credentials.

## Rebuild on an Apple silicon Mac

Use Terminal on the host for the commands below. Install Xcode Command Line Tools if `git` or `ditto` is missing. The original host had 10 CPU cores and 16 GiB RAM. The final allocation was verified inside the guest as 6 CPUs and 10 GiB. This leaves limited memory for host apps; increasing RAM did not establish that scrolling was fixed. Leave substantial free disk space for the roughly 21 GB download, extracted image, and disk changes. APFS clones share blocks, so apparent sizes do not sum to reclaimable storage.

This guide uses a new location under Library to avoid tying a future setup to the old workspace. Keep these variables in the same Terminal session:

```sh
LAB="$HOME/Library/Application Support/Respondus VM Lab"
export TART_HOME="$LAB/state"
export TART_NO_AUTO_PRUNE=1
TART="$LAB/tools/tart.app/Contents/MacOS/tart"
IMAGE='ghcr.io/cirruslabs/macos-sonoma-vanilla@sha256:7ea0d508380b63f13c94ee72cd22ca3dd9ec5cdf4a5ae14b2ae2ce6a6603fba6'
mkdir -p "$LAB/tools" "$TART_HOME"
```

### 1. Install the pinned Tart version

The original 2.40.1 release API currently resolves its asset to the URL below. Download the exact archive and check its recorded SHA-256 before extracting:

```sh
curl -fL 'https://github.com/openai/tart/releases/download/2.40.1/tart.tar.gz' -o "$LAB/tools/tart.tar.gz"
printf '%s  %s\n' '363e2701154a8155cbc1bb6d845430c9b42697d2a186bc49574471ca2877db46' "$LAB/tools/tart.tar.gz" | shasum -a 256 -c -
tar -xzf "$LAB/tools/tart.tar.gz" -C "$LAB/tools"
codesign --verify --deep --strict "$LAB/tools/tart.app"
"$TART" --version
```

Stop if checksum or signature verification fails. Do not bypass a macOS security warning. Future Apple or registry changes may require revisiting this pinned version.

### 2. Create and size the guest

Use a new Tart home as above. Do not use `--overwrite` against an existing VM.

```sh
"$TART" clone "$IMAGE" respondus-lab --concurrency 2
"$TART" set respondus-lab --cpu 6 --memory 10240
"$TART" get respondus-lab --format json
"$TART" run respondus-lab --no-clipboard --no-audio --no-usb-accessories
```

The pinned image supplies the 50 GB logical disk. Log in as `admin` / `admin`. Leave this Terminal open. In a second host Terminal, define the same variables when running later host commands. The original guest was macOS 14.8.7, build 23J520, arm64. A pinned image can become unavailable upstream; no disk image is stored in this repo.

### 3. Install Rosetta inside the guest

Open Terminal inside the guest and run:

```sh
sudo softwareupdate --install-rosetta
```

Read and accept Apple's license interactively if you agree. For an explicitly approved unattended installation, the command used in the original lab was `sudo softwareupdate --install-rosetta --agree-to-license`.

Verify inside the guest:

```sh
arch -x86_64 uname -m
sysctl -n hw.logicalcpu hw.memsize
sw_vers
```

Expected architecture output: `x86_64`. Expected CPU and memory outputs: `6` and `10737418240`. Rosetta was necessary for the tested Intel-only Respondus build.

### 4. Prepare the Respondus files on the host

Use your institution's authorized installation on the host. The tested build was LockDown Browser 2.1.6, build 7636, with executable SHA-256:

```text
d4e99d58b32bef8cb42160c7793225a66f0f0d090586aa77bb09fa9f1f1218c2
```

Its signing team was `8CA6NAN723`. Newer authorized versions may differ and require their own testing. The repo does not distribute Respondus or an installation ID.

Copying only the app caused a missing-resources error. The working guest also needed the exact host installation file at `/Library/Application Support/Respondus LockDown Browser/config/id.txt`. Preserve your own installation's file. Do not invent a value, copy unrelated preferences or keychains, or commit it.

On the host:

```sh
codesign --verify --deep --strict '/Applications/LockDown Browser.app'
shasum -a 256 '/Applications/LockDown Browser.app/Contents/MacOS/LockDown Browser'
test -f '/Library/Application Support/Respondus LockDown Browser/config/id.txt'
ditto -c -k --sequesterRsrc --keepParent '/Applications/LockDown Browser.app' "$LAB/respondus-app.zip"
cp '/Library/Application Support/Respondus LockDown Browser/config/id.txt' "$LAB/id.txt"
```

### 5. Transfer only those files

In the guest's System Settings > General > Sharing, enable Remote Login for `admin`. This exposes guest SSH to networks permitted by the VM's networking; no host Remote Login change is needed. Turn it off after transfer if you do not need it.

In the second host Terminal:

```sh
GUEST_IP="$("$TART" ip respondus-lab)"
ssh-keyscan "$GUEST_IP" > "$LAB/guest-host-keys.candidate"
ssh-keygen -lf "$LAB/guest-host-keys.candidate"
```

In guest Terminal, get the genuine fingerprints:

```sh
for key in /etc/ssh/ssh_host_*_key.pub; do ssh-keygen -lf "$key"; done
```

Compare key types and fingerprints. Only after they agree, trust the scanned keys and transfer:

```sh
mv "$LAB/guest-host-keys.candidate" "$LAB/known_hosts"
scp -o StrictHostKeyChecking=yes -o UserKnownHostsFile="$LAB/known_hosts" "$LAB/respondus-app.zip" "$LAB/id.txt" "admin@$GUEST_IP:./"
```

Enter the guest password when prompted. If recreating a VM changes its keys, repeat the fingerprint check; do not disable host-key verification.

### 6. Install the files inside the guest

Run in guest Terminal:

```sh
ditto -x -k "$HOME/respondus-app.zip" "$HOME/respondus-stage"
sudo ditto "$HOME/respondus-stage/LockDown Browser.app" '/Applications/LockDown Browser.app'
sudo mkdir -p '/Library/Application Support/Respondus LockDown Browser/config'
sudo install -o root -g wheel -m 0644 "$HOME/id.txt" '/Library/Application Support/Respondus LockDown Browser/config/id.txt'
codesign --verify --deep --strict '/Applications/LockDown Browser.app'
shasum -a 256 '/Applications/LockDown Browser.app/Contents/MacOS/LockDown Browser'
shasum -a 256 '/Library/Application Support/Respondus LockDown Browser/config/id.txt'
```

Compare the executable and configuration hashes with your host copies. Do not publish the configuration value. Once verified, delete the guest staging folder and transfer archives through Finder; keep the installed app and installed configuration.

Launch LockDown Browser from Applications for an ordinary startup check outside an exam. The earlier host-only startup showed update error `a4`; the internet-enabled setup reached blocked-app warnings. One offline attempt exited with SIGSEGV after the error notice; its cause was not established. Reaching startup or a demo is not proof of complete exam support.

### 7. Use the standalone launcher

The `Open Respondus VM.command` in this repo uses the new Library location. Make it executable if the file was downloaded without its executable bit:

```sh
chmod +x 'Open Respondus VM.command'
```

Double-click it in Finder. Keep the new Terminal window open. After the desktop loads, quit ChatGPT manually and verify the VM stays open. That final lifecycle test requires the user because the agent cannot control ChatGPT or the terminal app through Computer Use.

To use a different lab directory, edit the launcher's `LAB` assignment or set `RESPONDUS_VM_LAB` when running it from Terminal. The old workspace launcher continues to use the original disk location; it has not been moved by this guide.

## Stop, inspect, or change resources

Using the host variables from the rebuild section:

```sh
"$TART" list
"$TART" get respondus-lab --format json
"$TART" stop respondus-lab --timeout 30
```

Shut down before changing active resources, then relaunch:

```sh
"$TART" set respondus-lab --cpu 6 --memory 10240
```

CPU and memory changes are applied at the next full start. For host-only networking, add `--net-host` to `run`. That prevents normal public internet access while still allowing guest-host communication. It may break Respondus update checks. NAT does not share host files, but it permits network traffic; it is not complete network isolation.

## Optional exact backup

A recipe rebuilds the environment, not every change or login state in an existing disk. To preserve the exact working disk, stop it and export outside this repository:

```sh
"$TART" stop respondus-lab --timeout 30
"$TART" export respondus-lab "$HOME/respondus-lab.tvm"
```

Restore to a new unused name with `"$TART" import "$HOME/respondus-lab.tvm" respondus-lab-restored`. Treat exports as private because they can contain guest accounts, browser sessions, and files. Export/import was not performed during this documentation task; budget enough disk space first.

## Storage cleanup on the original Mac

The working `respondus-lab` disk is the only VM needed by the original launcher. The earlier `respondus-lab-pretest` and `respondus-lab-ready` snapshots both predated installation configuration staging. The pinned OCI cache can be downloaded again. Those three unused entries were selected for removal at the user's request. See [cleanup record](cleanup.md) for the verified result and actual reclaimed capacity.

No general `tart prune` command is needed. Target exact known names after checking they are stopped; APFS shared blocks mean deleting a 25 GB clone may reclaim much less than 25 GB.

## Verification and limits

The source VM configuration and launcher were inspected on November 27, 2026. Its saved allocation was 6 CPUs, 10240 MB RAM, and a 50 GB logical disk. Earlier restarts verified the allocation from inside the guest. This recipe was reviewed and the launcher syntax checked; a fresh 21 GB image download, Rosetta install, and full rebuild were not repeated. No exam was opened for this documentation task.

The optional reverse-engineering probes, REA, and Ghidra are not required to start this VM and are omitted from the rebuild. This is an environment guide, not an app-detection bypass guide.

References: [Tart quick start](https://tart.run/quick-start/), [Tart source and releases](https://github.com/cirruslabs/tart), [Respondus missing installation resources](https://support.respondus.com/hc/en-us/articles/20997147306523--Error-loading-application-resources-A-resource-file-is-either-missing-or-has-been-corrupted), [Respondus update error a4](https://support.respondus.com/hc/en-us/articles/4409604127899-Update-Check-Failed-Error-Code-a4), [Respondus VM restrictions](https://support.respondus.com/hc/en-us/articles/4409604116123-I-receive-a-warning-The-browser-cant-be-used-in-virtual-machine-software-such-as-Virtual-PC-VMWare-and-Parallels).
