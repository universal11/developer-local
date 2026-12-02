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

To run custom setup after the built-in provisioners, create an `after.sh`
file next to the Vagrantfile. Vagrant runs it as root inside the VM whenever
provisioning runs (including `vagrant provision`); it is skipped if absent.
Only use trusted scripts, and keep secrets out of the shared project folder.
