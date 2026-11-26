packer {
  required_plugins {
    virtualbox = {
      source  = "github.com/hashicorp/virtualbox"
      version = "~> 1"
    }
    vagrant = {
      source  = "github.com/hashicorp/vagrant"
      version = "~> 1"
    }
  }
}

source "virtualbox-iso" "debian" {
  guest_os_type = "Debian_64"
  iso_url       = "https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.8.0-amd64-netinst.iso"
  iso_checksum  = "825d85a068532854f81c2d99a1890d8dfa969beeafd2ace976d86fb22ca5a3b0e4012f8b681682e668db3b883bd5f4e3dcdbdb2685f945a27aef0230558eaadb"

  disk_size = 15360   # MB
  memory    = 1024
  cpus      = 1
  headless  = true

  http_directory = "."
  boot_wait      = "5s"
  boot_command = [
    "<esc><wait>",
    "auto url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.cfg ",
    "hostname=bstion domain=local<enter>"
  ]

  ssh_username     = "vagrant"
  ssh_password     = "vagrant"
  ssh_timeout      = "30m"
  shutdown_command = "sudo shutdown -P now"

  guest_additions_mode = "disable"
}

build {
  sources = ["source.virtualbox-iso.debian"]

  # Install Vagrant's insecure key so "vagrant ssh" works on first boot
  provisioner "shell" {
    inline = [
      "mkdir -p /home/vagrant/.ssh",
      "curl -fsSL https://raw.githubusercontent.com/hashicorp/vagrant/main/keys/vagrant.pub -o /home/vagrant/.ssh/authorized_keys",
      "chmod 700 /home/vagrant/.ssh && chmod 600 /home/vagrant/.ssh/authorized_keys"
    ]
  }

  post-processor "vagrant" {
    output = "debian-lvm.box"
  }
}

