# FloppyGameLauncher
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
 | |-----------| |
 | "-----------' |
 |  .-----.-..   |
 |  |     | || |||
 |  |     | || \/|
 "--^-----^-^^---'
```
Turn floppy disks into physical launch cartridges for modern software.

Insert a **real floppy disk** containing a small text configuration file and automatically launch a game, an application, a folder or a website.

[![Release](https://img.shields.io/github/v/release/exlorvea/FloppyGameLauncher?sort=semver)](https://github.com/exlorvea/FloppyGameLauncher/releases/latest)
![License](https://img.shields.io/github/license/exlorvea/FloppyGameLauncher)
![Windows](https://img.shields.io/badge/Windows-1.0.0-0078D4)
![Linux](https://img.shields.io/badge/Linux-1.0.0-4EAA25)
![PowerShell](https://img.shields.io/badge/PowerShell-Windows-blue)
![Bash](https://img.shields.io/badge/Bash-Linux-4EAA25)
![Last Commit](https://img.shields.io/github/last-commit/exlorvea/FloppyGameLauncher)
![Stars](https://img.shields.io/github/stars/exlorvea/FloppyGameLauncher)



---
```text                                                                                
 ▄████▄ ▄▄▄▄   ▄▄▄  ▄▄ ▄▄ ▄▄▄▄▄▄   ▄▀▀▄     ▄█████ ▄▄▄▄  ▄▄▄▄▄ ▄▄▄▄  ▄▄ ▄▄▄▄▄▄ ▄▄▄▄ 
 ██▄▄██ ██▄██ ██▀██ ██ ██   ██     ▄▀▀▄ ▄   ██     ██▄█▄ ██▄▄  ██▀██ ██   ██  ███▄▄ 
 ██  ██ ██▄█▀ ▀███▀ ▀███▀   ██     ▀▄▄▀▀▄   ▀█████ ██ ██ ██▄▄▄ ████▀ ██   ██  ▄▄██▀ 
 ```
## About & Credits

This project is a heavily upgraded version of the concept created by Mryeester.

- **The inspiration:** [It looks Wrong...but feels so Right](https://www.youtube.com/watch?v=zhoQRKMlCw4) by Mryeester.
- **The original code:** [Mryeester's base script](https://docs.google.com/document/d/1yg9BWe7kBFjTwTyWi0L2tFu5VSmvwbOzZkayw_Qhnw0).

The original concept used a Steam game ID. FloppyGameLauncher uses a simple `target=` configuration to turn physical floppy disks into launch media for modern software.

---                                                                   
 ```text                                                                    
 ██  ██  ▄▄▄  ▄▄   ▄▄   ██ ▄▄▄▄▄▄   ██     ██  ▄▄▄  ▄▄▄▄  ▄▄ ▄▄  ▄▄▄▄ 
 ██████ ██▀██ ██ ▄ ██   ██   ██     ██ ▄█▄ ██ ██▀██ ██▄█▄ ██▄█▀ ███▄▄ 
 ██  ██ ▀███▀  ▀█▀█▀    ██   ██      ▀██▀██▀  ▀███▀ ██ ██ ██ ██ ▄▄██▀
 ```
## How It Works

1. A lightweight background launcher watches your floppy reader.
2. Insert a floppy disk with a `game.txt` file at its root.
3. The launcher reads the configured target and asks the operating system to open it.
4. Insert another floppy to launch something else.

A floppy does not need to contain the game itself. It only holds the launch configuration.

Example:

```text
target=steam://rungameid/730
```

Or:

```text
target=https://www.wikipedia.org/
```

Both examples can be used on Windows and Linux when the appropriate application is installed. Local paths depend on the operating system. Use trusted floppies.

---                                                                   
 ```text                                                                    
▄█████ ▄▄ ▄▄  ▄▄▄   ▄▄▄   ▄▄▄▄ ▄▄▄▄▄   ▄▄ ▄▄  ▄▄▄  ▄▄ ▄▄ ▄▄▄▄    ▄▄▄▄  ▄▄     ▄▄▄ ▄▄▄▄▄▄ ▄▄▄▄▄  ▄▄▄  ▄▄▄▄  ▄▄   ▄▄ 
██     ██▄██ ██▀██ ██▀██ ███▄▄ ██▄▄    ▀███▀ ██▀██ ██ ██ ██▄█▄   ██▄█▀ ██    ██▀██  ██   ██▄▄  ██▀██ ██▄█▄ ██▀▄▀██ 
▀█████ ██ ██ ▀███▀ ▀███▀ ▄▄██▀ ██▄▄▄     █   ▀███▀ ▀███▀ ██ ██   ██    ██▄▄▄ ██▀██  ██   ██    ▀███▀ ██ ██ ██   ██ 

 ```
## Choose your platform

| Platform | Implementation | Installation and documentation |
| --- | --- | --- |
| Windows | PowerShell + VBScript | [Windows README](FloppyGameLauncher_windows/README.md) |
| Linux | Bash + systemd user service | [Linux README](FloppyGameLauncher_linux/README.md) |

The Windows edition is the original implementation. The Linux edition reaches its first stable version, **1.0.0**, with automatic media detection, manual launch, multiple targets, validation of local targets, logs, installation and uninstallation, and Bash/Zsh completion.

### Feature overview

| Feature | Windows (current implementation) | Linux 1.0.0 |
| --- | --- | --- |
| Automatic launch on floppy insertion | Yes | Yes |
| Steam game-ID URI | Yes | Yes |
| HTTP(S) websites | Yes | Yes |
| Local applications and folders | Yes | Yes, explicit approval required |
| Multiple targets | One target recommended | Yes |
| Manual relaunch and status commands | Not available | Yes |
| Journal logging and CLI completion | Not available | Yes |
| Automatic start with user session | Windows Startup folder | systemd user service |

The Linux edition has been tested on Debian 13 KDE Plasma (X11) using a USB TEAC floppy reader. Check the [Linux requirements and limitations](FloppyGameLauncher_linux/README.md#requirements) before installing on another distribution or desktop.


---                                                                   
 ```text                                                                    
████▄   ▄▄▄  ▄▄   ▄▄ ▄▄  ▄▄ ▄▄     ▄▄▄   ▄▄▄  ▄▄▄▄  
██  ██ ██▀██ ██ ▄ ██ ███▄██ ██    ██▀██ ██▀██ ██▀██ 
████▀  ▀███▀  ▀█▀█▀  ██ ▀██ ██▄▄▄ ▀███▀ ██▀██ ████▀ 
                                                    
 ```
## Download

See the [releases page](https://github.com/exlorvea/FloppyGameLauncher/releases) for published versions, or use the files in the platform-specific directories.


---

## Portfolio

[Read more about how FloppyGameLauncher started and how I ported it to Linux](https://exlorvea.github.io/leo-linux-portefolio/projet_FloppyGameLauncher.html) (in French).
---
```text                                          
  ██     ▄▄  ▄▄▄▄ ▄▄▄▄▄ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄ 
  ██     ██ ██    ██▄▄  ███▄██ ███▄▄ ██▄▄  
  ██████ ██ ▀████ ██▄▄▄ ██ ▀██ ▄▄██▀ ██▄▄▄
 ```                                                               
## License

FloppyGameLauncher is free and open-source software under the GNU General Public License v3. See [LICENSE](LICENSE).
