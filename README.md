# developer-local
A local development environment

`Vagrantfile.local.example` is loaded by default. Copy it to
`Vagrantfile.local` to configure local settings; when present, that file is
loaded instead of the example. Both files are loaded as Ruby code, so only use
trusted content. `Vagrantfile.local` is ignored by Git and is also accessible
inside the VM through `/vagrant`.

Set `ALLOW_REMOTE = true` in `Vagrantfile.local` to expose RDP on all host
interfaces. The default, `false`, allows connections only from the host via
`127.0.0.1`. Run `vagrant reload` after changing it. Change the default
`vagrant` password before allowing remote connections.
