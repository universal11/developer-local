# developer-local

A local Ubuntu 24.04 desktop development VM, managed with Vagrant and VirtualBox
and accessed over RDP (xrdp).

## Usage

```sh
vagrant up       # first run installs the desktop; takes a while
vagrant reload   # reboot once after the first provision
```

Connect with an RDP client to `127.0.0.1:3389` (user `vagrant`, password
`vagrant`). Change the default password, especially before enabling remote
access. If the port was taken, run `vagrant port` to see the actual one.

## Configuration

`Vagrantfile.local.example` is loaded first and provides the defaults. Put your
own settings in `Vagrantfile.local`, which is loaded afterward and overrides
them. It is ignored by Git and is also visible inside the VM through `/vagrant`.

| Setting        | Purpose                                                    |
| -------------- | ---------------------------------------------------------- |
| `VM_MEMORY`    | VM memory in MB                                            |
| `VM_CPUS`      | Number of CPUs                                             |
| `RDP_PORT`     | Host RDP port (auto-corrects if taken)                     |
| `ALLOW_REMOTE` | `true` exposes RDP on all host interfaces; default `false` |
| `VM_DIR`       | VirtualBox machine folder (uncomment in the example file)  |

Notes:

- Both files are loaded as Ruby code, so only use trusted content.
- Ruby may warn when a local setting redefines a constant from the example.
- Run `vagrant reload` after changing `ALLOW_REMOTE`.
- `VM_DIR` only applies when the VM is first created.

## Display and clipboard

Provisioning replaces Bento's headless VirtualBox Guest Additions with Ubuntu's
guest utilities and X11 integration. Run `vagrant reload` after provisioning so
the updated guest components and desktop start.

- **Clipboard:** the VirtualBox shared clipboard is bidirectional for the VM
  console. In an RDP session, clipboard sharing uses RDP clipboard redirection,
  which must be enabled in the RDP client.
- **Multiple monitors:** the VM supports up to 4 virtual monitors. In the
  VirtualBox window, use View > Virtual Screen N or the guest's display
  settings. For RDP, enable multi-monitor in your client, e.g. `mstsc /multimon`,
  `xfreerdp /multimon /monitors:0,1`, or "Use all my monitors" in Windows
  App/Remmina. Run `vagrant reload` to apply.

## Installed developer tools

- PHP 8.3 CLI and Composer system-wide (`php8.3`, `composer`), plus the Laravel
  installer for the `vagrant` user. Start a new shell to use `laravel`.
- `n` with the latest Node.js LTS system-wide under `/usr/local`. Run
  `sudo n lts` to update, or reprovision to select the latest LTS again.

## Custom setup

Edit `after_install.sh` next to the Vagrantfile. Vagrant runs it as root inside
the VM whenever provisioning runs (including `vagrant provision`). Only use
trusted commands, and keep secrets out of the shared project folder.
