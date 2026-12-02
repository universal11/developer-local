# developer-local
A local development environment

`Vagrantfile.local.example` is loaded first to provide defaults. Configure
local settings in `Vagrantfile.local`; when present, it is loaded afterward
and can override those defaults, including `VM_MEMORY`, `VM_CPUS`, and
`RDP_PORT`. Both files are loaded as Ruby code, so only use trusted content.
`Vagrantfile.local` is ignored by Git and is also accessible inside the VM
through `/vagrant`. Ruby may warn when a local setting redefines a constant
from the example.

Set `ALLOW_REMOTE = true` in `Vagrantfile.local` to expose RDP on all host
interfaces. The default, `false`, allows connections only from the host via
`127.0.0.1`. Run `vagrant reload` after changing it. Change the default
`vagrant` password before allowing remote connections.

Set both `FLUXUI_USERNAME` (your Flux account email) and `FLUXUI_PASSWORD`
(your license key) in `Vagrantfile.local` to create
`~/fluxui/auth.json` for Composer during provisioning. The file is owned by
`vagrant` and readable only by that user. Existing Composer credentials for
other repositories are preserved. Leave both settings as `nil` to skip this.
Run `vagrant provision` after changing them. The local configuration is
shared with the VM via `/vagrant`; protect access to it and do not commit it.

To run custom setup after the built-in provisioners, edit `after_install.sh`
next to the Vagrantfile. Vagrant runs it as root inside the VM whenever
provisioning runs (including `vagrant provision`). Only use trusted commands,
and keep secrets out of the shared project folder.
