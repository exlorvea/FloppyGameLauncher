# FloppyGameLauncher — Linux v1.0.0
```text
 ███████╗██╗      ██████╗ ██████╗ ██████╗ ██╗   ██╗ ██████╗  █████╗ ███╗   ███╗███████╗██╗      █████╗ ██╗   ██╗███╗   ██╗ ██████╗██╗  ██╗███████╗██████╗ 
 ██╔════╝██║     ██╔═══██╗██╔══██╗██╔══██╗╚██╗ ██╔╝██╔════╝ ██╔══██╗████╗ ████║██╔════╝██║     ██╔══██╗██║   ██║████╗  ██║██╔════╝██║  ██║██╔════╝██╔══██╗
 █████╗  ██║     ██║   ██║██████╔╝██████╔╝ ╚████╔╝ ██║  ███╗███████║██╔████╔██║█████╗  ██║     ███████║██║   ██║██╔██╗ ██║██║     ███████║█████╗  ██████╔╝
 ██╔══╝  ██║     ██║   ██║██╔═══╝ ██╔═══╝   ╚██╔╝  ██║   ██║██╔══██║██║╚██╔╝██║██╔══╝  ██║     ██╔══██║██║   ██║██║╚██╗██║██║     ██╔══██║██╔══╝  ██╔══██╗
 ██║     ███████╗╚██████╔╝██║     ██║        ██║   ╚██████╔╝██║  ██║██║ ╚═╝ ██║███████╗███████╗██║  ██║╚██████╔╝██║ ╚████║╚██████╗██║  ██║███████╗██║  ██║
 ╚═╝     ╚══════╝ ╚═════╝ ╚═╝     ╚═╝        ╚═╝    ╚═════╝ ╚═╝  ╚═╝╚═╝     ╚═╝╚══════╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═══╝ ╚═════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
```
  ```Plaintext                                                                                                                                                       
 .-.-----------.-.
 | |---FLOPPY--|#|
 | |---GAME----| |
 | |-LAUNCHER--| |
 | |---LINUX---| |
 | "-----------' |
 |  .-----.-..   |
 |  |     | || |||
 |  |     | || \/|
 "--^-----^-^^---'

            .-"""-.
           '       \
          |,.  ,-.  |
          |()L( ()| |
          |,'  `".| |
          |.___.',| `
         .j `--"' `  `.
        / '        '   \
       / /          `   `.
      / /            `    .
     / /              l   |
    . ,               |   |
    ,"`.             .|   |
 _.'   ``.          | `..-'l
|       `.`,        |      `.
|         `.    __.j         )
|__        |--""___|      ,-'
   `"--...,+""""   `._,.-' mh   

```


Turn physical floppy disks into launch cartridges for games, applications, folders and websites.

The Linux edition uses Bash, udev, UDisks2 and a systemd user service. It detects new floppy media, reads the configuration, then submits the requested launches in the current graphical session. No root privileges are required.

**Tested platform:** Debian 13, KDE Plasma (X11), USB TEAC floppy reader. Other Linux setups may work if they meet the requirements below, but have not been verified.


---
```text
█████▄  ▄▄▄▄▄  ▄▄▄  ▄▄ ▄▄ ▄▄ ▄▄▄▄  ▄▄▄▄▄ ▄▄   ▄▄ ▄▄▄▄▄ ▄▄  ▄▄ ▄▄▄▄▄▄ ▄▄▄▄ 
██▄▄██▄ ██▄▄  ██▀██ ██ ██ ██ ██▄█▄ ██▄▄  ██▀▄▀██ ██▄▄  ███▄██   ██  ███▄▄ 
██   ██ ██▄▄▄ ▀███▀ ▀███▀ ██ ██ ██ ██▄▄▄ ██   ██ ██▄▄▄ ██ ▀██   ██  ▄▄██▀ 
                 ▀▀                                                        
 ```
## Requirements

- A graphical Linux desktop with Bash, udev, UDisks2 and systemd **254 or later**.
- A running systemd user manager and an active `graphical-session.target`.
- A floppy reader identified by udev as `ID_DRIVE_FLOPPY=1`, with valid media-change events, `DISKSEQ` and filesystem properties.
- The following standard utilities:

| Package or component | Commands |
| --- | --- |
| util-linux | `lsblk`, `findmnt`, `flock` |
| udev | `udevadm` |
| UDisks2 | `udisksctl` |
| xdg-utils | `xdg-open` |
| systemd | `systemctl`, `systemd-run`, `journalctl` |
| GNU coreutils | `cat`, `realpath`, `head`, `timeout`, `stdbuf`, `mktemp`, `rm`, `stat`, `install`, `dirname`, `cp`, `rmdir`, `mv`, `mkdir`, `ln` |

The installer checks its dependencies before modifying files. Steam and other target applications must already be installed if you intend to launch them; they are not launcher dependencies. Zsh is optional.

---
```text                                     
██ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄▄ ▄▄▄  ▄▄    ▄▄     ▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄    ▄▄▄  ▄▄  ▄▄ ▄▄▄▄    ▄▄ ▄▄ ▄▄▄▄  ▄▄▄▄   ▄▄▄ ▄▄▄▄▄▄ ▄▄▄▄▄  ▄▄▄▄ 
██ ███▄██ ███▄▄   ██  ██▀██ ██    ██    ██▀██  ██   ██ ██▀██ ███▄██   ██▀██ ███▄██ ██▀██   ██ ██ ██▄█▀ ██▀██ ██▀██  ██   ██▄▄  ███▄▄ 
██ ██ ▀██ ▄▄██▀   ██  ██▀██ ██▄▄▄ ██▄▄▄ ██▀██  ██   ██ ▀███▀ ██ ▀██   ██▀██ ██ ▀██ ████▀   ▀███▀ ██    ████▀ ██▀██  ██   ██▄▄▄ ▄▄██▀ 
```

## Installation and updates

Download the Linux package from the [releases page](https://github.com/exlorvea/FloppyGameLauncher/releases), or obtain all the files in the [Linux source directory](https://github.com/exlorvea/FloppyGameLauncher/tree/main/FloppyGameLauncher_linux).

Extract the package, open a terminal in the extracted directory from your graphical session and run:

```bash
bash ./install.sh
```

**Do not use sudo.** The installer places the launcher in `~/.local/bin/floppydisklinux` and enables and starts the user service.

To update an existing installation, run the new version's installer. There is no need to uninstall first. Existing configuration and approved targets are preserved. On a synchronous installation failure, the installer attempts to restore the previous program files and service state.

Bash and Zsh (if installed) completion is enabled by default through a guarded line in their interactive startup files. Open a new terminal to use completion. To skip startup-file changes, run:

```bash
bash ./install.sh --no-completion-setup
```

This still installs the completion definitions and leaves any existing completion setup untouched.

If the command is not in your PATH, use `~/.local/bin/floppydisklinux`, or add the following line to your shell startup file:

```bash
export PATH="$HOME/.local/bin:$PATH"
```
---
```text                                             
█████▄ ▄▄▄▄  ▄▄▄▄▄ ▄▄▄▄   ▄▄▄  ▄▄▄▄  ▄▄▄▄▄    ▄▄▄    ▄▄▄▄▄ ▄▄     ▄▄▄  ▄▄▄▄  ▄▄▄▄  ▄▄ ▄▄   ▄▄▄▄  ▄▄  ▄▄▄▄ ▄▄ ▄▄ 
██▄▄█▀ ██▄█▄ ██▄▄  ██▄█▀ ██▀██ ██▄█▄ ██▄▄    ██▀██   ██▄▄  ██    ██▀██ ██▄█▀ ██▄█▀ ▀███▀   ██▀██ ██ ███▄▄ ██▄█▀ 
██     ██ ██ ██▄▄▄ ██    ██▀██ ██ ██ ██▄▄▄   ██▀██   ██    ██▄▄▄ ▀███▀ ██    ██      █     ████▀ ██ ▄▄██▀ ██ ██ 
```
## Prepare a floppy disk

Create a regular text file named `game.txt` at the root of a formatted floppy disk. A [sample configuration](game.txt) is included.

```text
# Launch a Steam game and open a website
target=steam://rungameid/730
target=https://www.wikipedia.org/

# Optional approved local program
# target=/usr/bin/konsole
```

Edit or uncomment the targets you want. The launcher supports multiple active `target=` lines and submits them in order without waiting for applications to close.

- Empty lines and full-line comments starting with `#` are ignored.
- Do not append inline comments to a target; a valid URL fragment such as `#section` is part of the target.
- LF, CRLF and an initial UTF-8 BOM are supported.
- The file must contain at most 65,536 bytes and no NUL bytes.
- A configuration without targets launches nothing and is logged.

Safely unmount the floppy before removing it. Reinsert it to trigger the launcher. If a floppy was already present when the service started, use the manual launch command.

### Supported targets

| Target type | Example |
| --- | --- |
| Steam game ID | `target=steam://rungameid/730` |
| Website | `target=https://www.wikipedia.org/` |
| Local executable | `target=/usr/bin/konsole` |
| Local file or folder | `target=/home/user/Games` |

Local paths must be approved first. Only Steam game-ID URIs and HTTP(S) URLs are accepted; other URI schemes, including `file://` and Epic-specific protocols, are not supported by this Linux edition.

### Approve a local target

Local paths must be absolute, resolve to a file or directory on verifiable fixed local block storage, and be explicitly approved.

The installer creates an empty, user-owned approval list with mode `600` when absent:

```text
~/.config/floppygamelauncher/allowed-targets.txt
```

If `XDG_CONFIG_HOME` is set, the path is instead `$XDG_CONFIG_HOME/floppygamelauncher/allowed-targets.txt`. Existing files, contents and permissions are preserved. If the file cannot be created or is unsuitable, the installer warns and HTTP(S)/Steam launches remain available.

For example, to approve Konsole if it is installed, check its canonical path:

```bash
command -v konsole
realpath -e /usr/bin/konsole
```

Open the approval list in a text editor and add the returned canonical path, one path per line. Only approve applications and files that you trust.

The list must be a readable regular file owned by you and must not be writable by group or others. If you need to correct its permissions:

```bash
chmod go-w -- "${XDG_CONFIG_HOME:-$HOME/.config}/floppygamelauncher/allowed-targets.txt"
```

Never store this list on the floppy. Paths on removable storage, including symbolic links resolving to such paths, are rejected.

---
```text

▄█████  ▄▄▄  ▄▄   ▄▄ ▄▄   ▄▄  ▄▄▄  ▄▄  ▄▄ ▄▄▄▄   ▄▄▄▄ 
██     ██▀██ ██▀▄▀██ ██▀▄▀██ ██▀██ ███▄██ ██▀██ ███▄▄ 
▀█████ ▀███▀ ██   ██ ██   ██ ██▀██ ██ ▀██ ████▀ ▄▄██▀ 
```
## Commands

| Short | Long | Purpose |
| --- | --- | --- |
| `-h` | `--help` | Display help |
| `-v` | `--version` | Display the version |
| `-s` | `--status` | Show the inserted floppy and its configured targets |
| `-r` | `--launch` | Manually launch targets without reinserting the floppy |
| `-d` | `--daemon` | Run the media monitor in the foreground |
| `-l` | `--log` | Display the latest 100 service journal entries |
| `-lf` | `--log --follow` | Follow the service journal in real time |

The log command also accepts `-l -f` or `--log -f`.

`--status` displays configured targets; it is not an approval check. Manual commands use the first reader with readable targets. A running daemon waits for a new insertion rather than automatically launching an already-present floppy at startup.

Applications are launched in separate transient user services, independent of the monitor and associated with the graphical session. The log reports submitted launch requests, not confirmation that the target application actually opened.

---
```text
▄█████ ▄▄▄▄▄ ▄▄▄▄  ▄▄ ▄▄ ▄▄  ▄▄▄▄ ▄▄▄▄▄   ▄▄   ▄▄  ▄▄▄  ▄▄  ▄▄  ▄▄▄   ▄▄▄▄ ▄▄▄▄▄ ▄▄   ▄▄ ▄▄▄▄▄ ▄▄  ▄▄ ▄▄▄▄▄▄    ▄▄▄  ▄▄  ▄▄ ▄▄▄▄    ▄▄▄▄▄▄ ▄▄▄▄   ▄▄▄  ▄▄ ▄▄ ▄▄▄▄  ▄▄    ▄▄▄▄▄  ▄▄▄▄ ▄▄ ▄▄  ▄▄▄   ▄▄▄ ▄▄▄▄▄▄ ▄▄ ▄▄  ▄▄  ▄▄▄▄ 
▀▀▀▄▄▄ ██▄▄  ██▄█▄ ██▄██ ██ ██▀▀▀ ██▄▄    ██▀▄▀██ ██▀██ ███▄██ ██▀██ ██ ▄▄ ██▄▄  ██▀▄▀██ ██▄▄  ███▄██   ██     ██▀██ ███▄██ ██▀██     ██   ██▄█▄ ██▀██ ██ ██ ██▄██ ██    ██▄▄  ███▄▄ ██▄██ ██▀██ ██▀██  ██   ██ ███▄██ ██ ▄▄ 
█████▀ ██▄▄▄ ██ ██  ▀█▀  ██ ▀████ ██▄▄▄   ██   ██ ██▀██ ██ ▀██ ██▀██ ▀███▀ ██▄▄▄ ██   ██ ██▄▄▄ ██ ▀██   ██     ██▀██ ██ ▀██ ████▀     ██   ██ ██ ▀███▀ ▀███▀ ██▄█▀ ██▄▄▄ ██▄▄▄ ▄▄██▀ ██ ██ ▀███▀ ▀███▀  ██   ██ ██ ▀██ ▀███▀ 

```
## Service management and troubleshooting

Check whether the monitor is enabled and running:

```bash
systemctl --user is-enabled floppygamelauncher.service
systemctl --user status floppygamelauncher.service
```

View and follow logs:

```bash
floppydisklinux -l
floppydisklinux -lf
```

Use Ctrl+C to stop following the journal. Manual command output goes directly to the terminal.

To run the daemon manually for debugging, stop the installed daemon first:

```bash
systemctl --user stop floppygamelauncher.service
floppydisklinux -d
```

Stop the foreground monitor with Ctrl+C, then restore the installed service:

```bash
systemctl --user start floppygamelauncher.service
```

If no floppy is detected, check the reader's udev properties and the active session:

```bash
lsblk -o NAME,PATH,TRAN,RM,HOTPLUG,SIZE,FSTYPE,MODEL
systemctl --user is-active graphical-session.target
```

Do not hardcode a device name such as `/dev/sdb`: it can change when a reader is reconnected.

---
```text                                                                               
██████ ▄▄▄  ▄▄▄▄     ▄▄▄▄  ▄▄▄  ▄▄   ▄▄ ▄▄▄▄  ▄▄    ▄▄▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄ 
  ██  ██▀██ ██▄██   ██▀▀▀ ██▀██ ██▀▄▀██ ██▄█▀ ██    ██▄▄    ██   ██ ██▀██ ███▄██ 
  ██  ██▀██ ██▄█▀   ▀████ ▀███▀ ██   ██ ██    ██▄▄▄ ██▄▄▄   ██   ██ ▀███▀ ██ ▀██ 
```

## Tab completion

Bash and Zsh completion definitions are installed in the user data directory. The managed startup line is added only once to `~/.bashrc` and, with Zsh installed, `${ZDOTDIR:-$HOME}/.zshrc`.

Open a new terminal after installation. Type `floppydisklinux --ver` and press Tab. Completion also works for the follow option after `--log` or `-l`.

The installer never executes your startup files. It leaves symlinks, non-text or non-writable startup files and edited managed entries untouched, with a warning. A startup file may be created if absent. For a custom ZDOTDIR, export it before installing and uninstalling. A change to XDG or completion paths may require manual adjustment of an old entry.

### Manual Bash setup

If bash-completion is already active, it loads the definition on demand. Alternatively, load it in the current Bash session:

```bash
source "${BASH_COMPLETION_USER_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion}/completions/floppydisklinux.bash"
```

You can add the same line to `~/.bashrc` for permanent manual setup.

### Manual Zsh setup

Add the following directory to `fpath` before your existing `compinit` initialization:

```zsh
fpath=("${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions" $fpath)
```

For the current session, after adding the directory:

```zsh
if (( ! $+functions[compdef] )); then
    autoload -Uz compinit
    compinit
fi
autoload -Uz _floppydisklinux
compdef _floppydisklinux floppydisklinux
```

Use your configured Zsh startup file for permanent manual setup.

---
```text                                                                             
▄█████ ▄▄▄▄▄  ▄▄▄▄ ▄▄ ▄▄ ▄▄▄▄  ▄▄ ▄▄▄▄▄▄ ▄▄ ▄▄    ▄▄▄  ▄▄  ▄▄ ▄▄▄▄    ▄▄ ▄▄ ▄▄  ▄▄  ▄▄▄  ▄▄   ▄▄ ▄▄  ▄▄   ▄▄    ▄▄ ▄▄   ▄▄ ▄▄ ▄▄▄▄▄▄ ▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄  ▄▄▄▄ 
▀▀▀▄▄▄ ██▄▄  ██▀▀▀ ██ ██ ██▄█▄ ██   ██   ▀███▀   ██▀██ ███▄██ ██▀██   ██▄█▀ ███▄██ ██▀██ ██ ▄ ██ ███▄██   ██    ██ ██▀▄▀██ ██   ██  ██▀██  ██   ██ ██▀██ ███▄██ ███▄▄ 
█████▀ ██▄▄▄ ▀████ ▀███▀ ██ ██ ██   ██     █     ██▀██ ██ ▀██ ████▀   ██ ██ ██ ▀██ ▀███▀  ▀█▀█▀  ██ ▀██   ██▄▄▄ ██ ██   ██ ██   ██  ██▀██  ██   ██ ▀███▀ ██ ▀██ ▄▄██▀ 
```

## Security and known limitations

- The floppy is a configuration medium, not an executable medium. The launcher never evaluates `game.txt` as shell code.
- Temporary mounts created by the launcher use `ro,noexec` and are verified and unmounted before targets are dispatched.
- Existing desktop mounts, even writable ones, are read without requesting writes or unmounting them. If mount ownership cannot be verified or a mount appears after a failed request, the automatic launch is skipped. Check the mount and retry manually. Never physically remove a disk that still needs to be safely unmounted.
- Mount IDs and media sequences are checked during reading and cleanup. These checks reduce races but are not an atomic compare-and-unmount operation; forced termination, media removal during I/O or asynchronous errors can leave a residual mount. No force-unmount or attempt to claim an unknown mount is made.
- Local paths and the approval list must reside on verifiable fixed storage. USB, loop, removable or hotpluggable devices and certain transports (including SAS) are conservatively rejected. Btrfs and ZFS may not expose a directly verifiable backing block device; local targets or approval lists may be rejected. These checks do not restrict URI targets.
- HTTP(S) syntax validation rejects ambiguous input, raw unsafe characters, invalid percent escapes and userinfo. It is not a full URI, DNS or IPv6 validator. **Use trusted floppies:** even an accepted URL can lead to unsafe content.
- Compatibility outside the tested Debian 13 KDE/X11 setup is not established. Older systemd versions, sessions without `graphical-session.target` and readers that do not emit the required udev properties are not supported by this version.

---

```text                                                                          
██  ██ ▄▄  ▄▄ ▄▄ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄▄ ▄▄▄  ▄▄    ▄▄     ▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄ 
██  ██ ███▄██ ██ ███▄██ ███▄▄   ██  ██▀██ ██    ██    ██▀██  ██   ██ ██▀██ ███▄██ 
▀████▀ ██ ▀██ ██ ██ ▀██ ▄▄██▀   ██  ██▀██ ██▄▄▄ ██▄▄▄ ██▀██  ██   ██ ▀███▀ ██ ▀██ 
```
## Uninstallation

From the same directory used to install:

```bash
bash ./uninstall.sh
```

This stops and disables the user service, removes the installed launcher, service file and completion definitions, and preserves existing configuration and journal entries (subject to journal retention).

Unchanged managed completion lines are removed while other startup-file content is preserved. A startup file created solely by the installer is removed only if it is still unchanged. Symlinked, edited or unusual startup files are left untouched with a warning.

Use the same XDG, ZDOTDIR and completion directory settings as during installation. Remove manual setup yourself if desired. Restart the shell to clear completion definitions already loaded in memory.

---
```text                                          
  ██     ▄▄  ▄▄▄▄ ▄▄▄▄▄ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄ 
  ██     ██ ██    ██▄▄  ███▄██ ███▄▄ ██▄▄  
  ██████ ██ ▀████ ██▄▄▄ ██ ▀██ ▄▄██▀ ██▄▄▄
 ```                                                               
## License

GNU General Public License v3. See the [project LICENSE](https://github.com/exlorvea/FloppyGameLauncher/blob/main/LICENSE). The standalone Linux package includes a copy.
