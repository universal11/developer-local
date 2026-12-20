# developer-local
A local development environment

`Vagrantfile.local.example` is loaded first to provide defaults. Configure
local settings in `Vagrantfile.local`; when present, it is loaded afterward
and can override those defaults, including `VM_MEMORY`, `VM_CPUS`, and
`RDP_PORT`. Uncomment and customize `VM_DIR` in `Vagrantfile.local.example`
to choose a VirtualBox machine folder. Both files are loaded as Ruby code, so
only use trusted content.
`Vagrantfile.local` is ignored by Git and is also accessible inside the VM
through `/vagrant`. Ruby may warn when a local setting redefines a constant
from the example.

Set `ALLOW_REMOTE = true` in `Vagrantfile.local` to expose RDP on all host
interfaces. The default, `false`, allows connections only from the host via
`127.0.0.1`. Run `vagrant reload` after changing it. Change the default
`vagrant` password before allowing remote connections.

Provisioning replaces Bento's headless VirtualBox Guest Additions with Ubuntu's
guest utilities and X11 integration. The VirtualBox shared clipboard is set to
bidirectional for the VM console; run `vagrant reload` after provisioning so
the updated guest components and desktop start. Clipboard sharing in an RDP
session uses RDP clipboard redirection instead, which must be enabled in the
RDP client.

Multiple monitors: the VM is configured with up to 4 virtual monitors for the
VirtualBox window (View > Virtual Screen N, or enable multi-monitor in the
guest's display settings). For RDP, enable multi-monitor in your client, e.g.
`mstsc /multimon`, `xfreerdp /multimon /monitors:0,1`, or "Use all my monitors"
in Windows App/Remmina. Run `vagrant reload` to apply.

When developer tools are enabled, provisioning installs PHP 8.3 CLI and
Composer system-wide (`php8.3` and `composer` commands), plus the Laravel
installer for the `vagrant` user. Start a new shell after provisioning to use
the `laravel` command.

Provisioning also installs `n` and uses it to install the latest Node.js LTS
system-wide under `/usr/local`. Run `sudo n lts` to update it later, or
reprovision to select the latest LTS again.

To run custom setup after the built-in provisioners, edit `after_install.sh`
next to the Vagrantfile. Vagrant runs it as root inside the VM whenever
provisioning runs (including `vagrant provision`). Only use trusted commands,
and keep secrets out of the shared project folder.
