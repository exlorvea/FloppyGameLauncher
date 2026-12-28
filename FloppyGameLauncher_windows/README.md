# FloppyGameLauncher — Windows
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
 | |--windows--| |
 | "-----------' |
 |  .-----.-..   |
 |  |     | || |||
 |  |     | || \/|
 "--^-----^-^^---'

         _.-;;-._
 '-..-'|   ||   |
 '-..-'|_.-;;-._|
 '-..-'|   ||   |
 '-..-'|_.-''-._|  


```

The original Windows implementation uses a PowerShell script to monitor a physical floppy drive and a VBScript wrapper to run it in the background.

[Back to the project overview](../README.md)

---
```text
█████▄  ▄▄▄▄▄  ▄▄▄  ▄▄ ▄▄ ▄▄ ▄▄▄▄  ▄▄▄▄▄ ▄▄   ▄▄ ▄▄▄▄▄ ▄▄  ▄▄ ▄▄▄▄▄▄ ▄▄▄▄ 
██▄▄██▄ ██▄▄  ██▀██ ██ ██ ██ ██▄█▄ ██▄▄  ██▀▄▀██ ██▄▄  ███▄██   ██  ███▄▄ 
██   ██ ██▄▄▄ ▀███▀ ▀███▀ ██ ██ ██ ██▄▄▄ ██   ██ ██▄▄▄ ██ ▀██   ██  ▄▄██▀ 
                 ▀▀                                                        
 ```
## Requirements

- Windows with Windows PowerShell and Windows Script Host.
- A working floppy drive with an assigned drive letter (usually `A:`).
- The applications you want to launch must already be installed.

---
```text                                     
██ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄▄ ▄▄▄  ▄▄    ▄▄     ▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄ 
██ ███▄██ ███▄▄   ██  ██▀██ ██    ██    ██▀██  ██   ██ ██▀██ ███▄██ 
██ ██ ▀██ ▄▄██▀   ██  ██▀██ ██▄▄▄ ██▄▄▄ ██▀██  ██   ██ ▀███▀ ██ ▀██ 

```
## Installation

1. Download [FloppyLauncher.ps1](FloppyLauncher.ps1) and [StartFloppyHidden.vbs](StartFloppyHidden.vbs).
2. Place the PowerShell script at `C:\FloppyLauncher.ps1`. The VBScript uses this exact path.
3. If your floppy drive is not `A:`, edit the `$FloppyDrive` variable in the PowerShell script.
4. Double-click `StartFloppyHidden.vbs` to run the listener without a visible console window.

The wrapper starts a PowerShell process with `-ExecutionPolicy Bypass`. Only run a copy of the script you trust. Do not change the system-wide execution policy for this application.

### Start automatically with Windows

1. Press **Win + R**.
2. Enter `shell:startup` and press Enter.
3. Place a shortcut to `StartFloppyHidden.vbs` in the Startup folder.

The listener will start when you sign in.

---
```text                                             
█████▄ ▄▄▄▄  ▄▄▄▄▄ ▄▄▄▄   ▄▄▄  ▄▄▄▄  ▄▄▄▄▄    ▄▄▄    ▄▄▄▄▄ ▄▄     ▄▄▄  ▄▄▄▄  ▄▄▄▄  ▄▄ ▄▄   ▄▄▄▄  ▄▄  ▄▄▄▄ ▄▄ ▄▄ 
██▄▄█▀ ██▄█▄ ██▄▄  ██▄█▀ ██▀██ ██▄█▄ ██▄▄    ██▀██   ██▄▄  ██    ██▀██ ██▄█▀ ██▄█▀ ▀███▀   ██▀██ ██ ███▄▄ ██▄█▀ 
██     ██ ██ ██▄▄▄ ██    ██▀██ ██ ██ ██▄▄▄   ██▀██   ██    ██▄▄▄ ▀███▀ ██    ██      █     ████▀ ██ ▄▄██▀ ██ ██ 
```
## Prepare a floppy disk

Create a text file named `game.txt` at the root of the floppy. A [sample file](game.txt) is included.

Keep **one active target line** in the current Windows implementation. Remove the other examples and avoid comments containing `target=`.

### Steam

```text
target=steam://rungameid/730
```

Replace the number with your Steam game ID.

### Local executable

```text
target=C:\Games\MyGame\game.exe
```

### Local folder

```text
target=C:\Games
```

### Website

```text
target=https://www.wikipedia.org/
```
---

```text
██  ██  ▄▄▄  ▄▄   ▄▄   ▄▄ ▄▄▄▄▄▄   ▄▄   ▄▄  ▄▄▄  ▄▄▄▄  ▄▄ ▄▄  ▄▄▄▄ 
██████ ██▀██ ██ ▄ ██   ██   ██     ██ ▄ ██ ██▀██ ██▄█▄ ██▄█▀ ███▄▄ 
██  ██ ▀███▀  ▀█▀█▀    ██   ██      ▀█▀█▀  ▀███▀ ██ ██ ██ ██ ▄▄██▀ 
```
## How it works

The background script checks the configured floppy drive every three seconds. When it sees `game.txt`, it extracts the first matching `target=` value and passes a supported URI or existing path to Windows.

After processing a target, the listener waits until the configuration file is no longer detected before allowing another automatic launch.

---

```text                                                                          
██ ▄█▀ ▄▄  ▄▄  ▄▄▄  ▄▄   ▄▄ ▄▄  ▄▄   ▄▄    ▄▄ ▄▄   ▄▄ ▄▄ ▄▄▄▄▄▄ ▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄  ▄▄▄▄ 
████   ███▄██ ██▀██ ██ ▄ ██ ███▄██   ██    ██ ██▀▄▀██ ██   ██  ██▀██  ██   ██ ██▀██ ███▄██ ███▄▄ 
██ ▀█▄ ██ ▀██ ▀███▀  ▀█▀█▀  ██ ▀██   ██▄▄▄ ██ ██   ██ ██   ██  ██▀██  ██   ██ ▀███▀ ██ ▀██ ▄▄██▀
```
## Known limitations

This documentation describes the current Windows source in the repository (script header version 1.0.0), not the Linux implementation.

- Only the first matching target is explicitly processed by the current script. Multi-target parsing and proper comment handling are planned for a future Windows update.
- Epic Games and other URI schemes containing characters besides letters in the scheme name are not handled reliably by the current URI matcher.
- There is no local-path approval list, explicit removable-storage restriction, manual launch CLI or built-in logging in the current Windows script.
- Only use trusted floppy disks and targets. Do not insert media from unknown sources while the listener is running.
- The Windows edition will be improved separately; Linux-only features are not available here.

---

```text                                                                          
██  ██ ▄▄  ▄▄ ▄▄ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄▄ ▄▄▄  ▄▄    ▄▄     ▄▄▄ ▄▄▄▄▄▄ ▄▄  ▄▄▄  ▄▄  ▄▄ 
██  ██ ███▄██ ██ ███▄██ ███▄▄   ██  ██▀██ ██    ██    ██▀██  ██   ██ ██▀██ ███▄██ 
▀████▀ ██ ▀██ ██ ██ ▀██ ▄▄██▀   ██  ██▀██ ██▄▄▄ ██▄▄▄ ██▀██  ██   ██ ▀███▀ ██ ▀██ 
```
## Uninstallation

Remove the shortcut from the Startup folder if you created one. Stop the corresponding background PowerShell process using Task Manager before deleting the script and wrapper. Do not terminate unrelated PowerShell processes.


---
```text                                          
  ██     ▄▄  ▄▄▄▄ ▄▄▄▄▄ ▄▄  ▄▄  ▄▄▄▄ ▄▄▄▄▄ 
  ██     ██ ██    ██▄▄  ███▄██ ███▄▄ ██▄▄  
  ██████ ██ ▀████ ██▄▄▄ ██ ▀██ ▄▄██▀ ██▄▄▄
 ```                                                               
## License

GNU General Public License v3. See the [project LICENSE](../LICENSE).
