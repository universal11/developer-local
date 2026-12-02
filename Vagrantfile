# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Ubuntu 24.04 LTS Desktop dev VM with RDP access (xrdp)
#
#   vagrant up            # first run installs the desktop; takes a while
#   vagrant reload        # reboot once after first provision
#   RDP to 127.0.0.1:3389  # user: vagrant / pass: vagrant (change it!)
#
# Canonical no longer publishes official Vagrant boxes for 24.04, so this
# starts from the bento server box and installs the Ubuntu desktop on top.

load File.join(__dir__, "Vagrantfile.local.example")
local_config = File.join(__dir__, "Vagrantfile.local")
load local_config if File.file?(local_config)

INSTALL_DEV_TOOLS      = true  # git, Docker + compose (for Laravel Sail), VS Code
INSTALL_GITHUB_DESKTOP = true  # community Linux build (shiftkey/desktop)

# Optional: folder where VirtualBox creates this VM's files (e.g. an external
# SSD). Only used when the VM is first created. Leave commented out, or set to
# nil or "", to use VirtualBox's default machine folder.
# VM_DIR = "/media/#{ENV['USER']}/T7/VirtualBox VMs"

Vagrant.configure("2") do |config|
  config.vm.box      = "bento/ubuntu-24.04"
  config.vm.hostname = VM_NAME

  # Custom VM location: point VirtualBox's machine folder at VM_DIR just
  # before `up`, then restore the default so other VMs aren't affected.
  vm_dir = defined?(VM_DIR) ? VM_DIR.to_s.strip : ""
  unless vm_dir.empty?
    config.trigger.before :up do |t|
      t.info = "Using VirtualBox machine folder: #{vm_dir}"
      t.ruby do |env, machine|
        unless File.directory?(vm_dir)
          abort "VM_DIR '#{vm_dir}' does not exist. Is the drive mounted?"
        end
        system("VBoxManage", "setproperty", "machinefolder", vm_dir) ||
          abort("Failed to set the VirtualBox machine folder.")
      end
    end

    config.trigger.after :up do |t|
      t.info = "Restoring the default VirtualBox machine folder"
      t.ruby do |env, machine|
        system("VBoxManage", "setproperty", "machinefolder", "default")
      end
    end
  end

  # RDP binds to localhost unless remote access is enabled.
  config.vm.network "forwarded_port",
    guest: 3389, host: RDP_PORT,
    host_ip: ALLOW_REMOTE ? "0.0.0.0" : "127.0.0.1",
    auto_correct: true, id: "rdp"

  # Default project share. For Sail, keep code inside the VM's own disk
  # (e.g. ~/code) - Docker bind mounts on vboxsf shares are slow.
  config.vm.synced_folder ".", "/vagrant"

  config.vm.provider "virtualbox" do |vb|
    vb.name   = VM_NAME
    vb.memory = VM_MEMORY
    vb.cpus   = VM_CPUS
    vb.gui    = false # you'll use RDP; set true to also see the console

    vb.customize ["modifyvm", :id, "--vram", "128"]
    vb.customize ["modifyvm", :id, "--graphicscontroller", "vmsvga"]
    vb.customize ["modifyvm", :id, "--clipboard-mode", "bidirectional"]
    vb.customize ["modifyvm", :id, "--audio-enabled", "off"]
  end

  # ---------------------------------------------------------------------------
  # Desktop + xrdp
  # ---------------------------------------------------------------------------
  config.vm.provision "desktop", type: "shell", inline: <<-SHELL
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive

    apt-get update
    apt-get -y upgrade
    apt-get install -y ubuntu-desktop-minimal xrdp

    # Boot into the graphical target
    systemctl set-default graphical.target

    # xrdp needs to read the TLS key
    adduser xrdp ssl-cert

    # Give RDP sessions the normal Ubuntu GNOME look (dock, theme, etc.)
    cat > /home/vagrant/.xsessionrc <<'EOF'
export GNOME_SHELL_SESSION_MODE=ubuntu
export XDG_CURRENT_DESKTOP=ubuntu:GNOME
export XDG_CONFIG_DIRS=/etc/xdg/xdg-ubuntu:/etc/xdg
EOF
    chown vagrant:vagrant /home/vagrant/.xsessionrc

    # Stop the "Authentication required to create a color profile" popups
    # that appear in xrdp sessions
    cat > /etc/polkit-1/rules.d/45-allow-colord.rules <<'EOF'
polkit.addRule(function(action, subject) {
  if (action.id == "org.freedesktop.color-manager.create-device" ||
      action.id == "org.freedesktop.color-manager.create-profile" ||
      action.id == "org.freedesktop.color-manager.delete-device" ||
      action.id == "org.freedesktop.color-manager.delete-profile" ||
      action.id == "org.freedesktop.color-manager.modify-device" ||
      action.id == "org.freedesktop.color-manager.modify-profile") {
    return polkit.Result.YES;
  }
});
EOF

    # Same for the "refresh system repositories" prompt
    cat > /etc/polkit-1/rules.d/46-allow-update-repo.rules <<'EOF'
polkit.addRule(function(action, subject) {
  if (action.id == "org.freedesktop.packagekit.system-sources-refresh") {
    return polkit.Result.YES;
  }
});
EOF

    systemctl enable xrdp
    systemctl restart xrdp
  SHELL

  # ---------------------------------------------------------------------------
  # Developer tools
  # ---------------------------------------------------------------------------
  if INSTALL_DEV_TOOLS
    config.vm.provision "devtools", type: "shell", inline: <<-SHELL
      set -euo pipefail
      export DEBIAN_FRONTEND=noninteractive

      apt-get install -y git curl wget gpg unzip build-essential \
        ca-certificates apt-transport-https

      # Docker + compose v2 (Laravel Sail uses `docker compose`)
      apt-get install -y docker.io docker-compose-v2
      systemctl enable --now docker
      usermod -aG docker vagrant

      # VS Code (Microsoft apt repo)
      wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
        | gpg --dearmor > /usr/share/keyrings/microsoft.gpg
      echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
        > /etc/apt/sources.list.d/vscode.list
      apt-get update
      apt-get install -y code

      mkdir -p /home/vagrant/code
      chown vagrant:vagrant /home/vagrant/code
    SHELL
  end

  if INSTALL_GITHUB_DESKTOP
    # Unofficial Linux build; failure here won't break the rest of the VM.
    config.vm.provision "github-desktop", type: "shell", inline: <<-SHELL
      export DEBIAN_FRONTEND=noninteractive
      {
        wget -qO- https://mirror.mwt.me/shiftkey-desktop/gpgkey \
          | gpg --dearmor > /usr/share/keyrings/mwt-desktop.gpg &&
        echo "deb [arch=amd64 signed-by=/usr/share/keyrings/mwt-desktop.gpg] https://mirror.mwt.me/shiftkey-desktop/deb/ any main" \
          > /etc/apt/sources.list.d/mwt-desktop.list &&
        apt-get update &&
        apt-get install -y github-desktop
      } || echo "WARNING: GitHub Desktop install failed; skipping."
    SHELL
  end

  flux_username = FLUXUI_USERNAME
  flux_password = FLUXUI_PASSWORD
  unless flux_username.nil? && flux_password.nil?
    unless [flux_username, flux_password].all? { |value| value.is_a?(String) && !value.empty? }
      abort "Set both FLUXUI_USERNAME and FLUXUI_PASSWORD to non-empty strings in Vagrantfile.local."
    end

    config.vm.provision "fluxui-auth", type: "shell", privileged: false, sensitive: true,
      env: { "FLUXUI_USERNAME" => flux_username, "FLUXUI_PASSWORD" => flux_password },
      inline: <<-SHELL
        set -eu
        python3 - <<'PYTHON'
import json
import os
from pathlib import Path
import tempfile

directory = Path.home() / "fluxui"
directory.mkdir(mode=0o700, parents=True, exist_ok=True)
auth_file = directory / "auth.json"
if auth_file.exists():
    with auth_file.open(encoding="utf-8") as existing:
        auth = json.load(existing)
else:
    auth = {}
auth.setdefault("http-basic", {})["composer.fluxui.dev"] = {
    "username": os.environ["FLUXUI_USERNAME"],
    "password": os.environ["FLUXUI_PASSWORD"],
}
temporary = None
try:
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", dir=directory, delete=False) as output:
        temporary = output.name
        json.dump(auth, output, indent=4)
        output.write("\\n")
    os.replace(temporary, auth_file)
finally:
    if temporary and os.path.exists(temporary):
        os.unlink(temporary)
PYTHON
      SHELL
  end

  after_script = File.join(__dir__, "after_install.sh")
  if File.file?(after_script)
    config.vm.provision "shell", path: after_script
  end

  config.vm.post_up_message = <<-MSG
    Ubuntu 24.04 Desktop dev VM is up.

    First boot? Run `vagrant reload` once so the graphical target starts.

    RDP: #{ALLOW_REMOTE ? "<host-LAN-IP>" : "127.0.0.1"}:#{RDP_PORT} (check `vagrant port` if it auto-corrected)
    Login: vagrant / vagrant  -- change with `vagrant ssh -c passwd`
  MSG
end
