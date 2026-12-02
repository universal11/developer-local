# developer-local
A local development environment

Set `ALLOW_REMOTE` in the Vagrantfile to control RDP access. The default,
`true`, exposes RDP on all host interfaces; set it to `false` to allow
connections only from the host via `127.0.0.1`. Run `vagrant reload` after
changing it. Change the default `vagrant` password before allowing remote
connections.
