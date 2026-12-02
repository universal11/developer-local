# developer-local
A local development environment

Copy `Vagrantfile.local.example` to `Vagrantfile.local` to configure local
settings. This file is ignored by Git and loaded as Ruby code, so only use
trusted content. It is also accessible inside the VM through `/vagrant`.

Set `ALLOW_REMOTE = true` in `Vagrantfile.local` to expose RDP on all host
interfaces. The default, `false`, allows connections only from the host via
`127.0.0.1`. Run `vagrant reload` after changing it. Change the default
`vagrant` password before allowing remote connections.
