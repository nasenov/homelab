resource "truenas_dataset" "vms" {
  name = "${truenas_pool.tank.name}/vms"

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_vm" "win11" {
  name                          = "win11"
  description                   = ""
  memory                        = 8192
  vcpus                         = 4
  cores                         = 4
  threads                       = 1
  cpu_mode                      = "HOST-PASSTHROUGH"
  enable_cpu_topology_extension = false
  pin_vcpus                     = false
  suspend_on_snapshot           = true
  trusted_platform_module       = true
  hyperv_enlightenments         = true
  bootloader                    = "UEFI"
  bootloader_ovmf               = "OVMF_CODE_4M.secboot.fd"
  enable_secure_boot            = true
  autostart                     = false
  hide_from_msr                 = false
  time                          = "LOCAL"
  shutdown_timeout              = 30
  arch_type                     = "x86_64"
  machine_type                  = "pc-q35-6.2"
  command_line_args             = ""
}

resource "truenas_vm_device" "win11_disk" {
  vm    = truenas_vm.win11.id
  order = 1001
  attributes = jsonencode({
    dtype  = "DISK"
    path   = "/dev/zvol/tank/vms/win11-pzmqme"
    type   = "VIRTIO"
    iotype = "THREADS"
    serial = "UISjPfEJ"
  })
}

resource "truenas_vm_device" "win11_nic" {
  vm    = truenas_vm.win11.id
  order = 1002
  attributes = jsonencode({
    dtype      = "NIC"
    type       = "VIRTIO"
    nic_attach = "bond0"
  })
}

resource "truenas_vm_device" "win11_display" {
  vm    = truenas_vm.win11.id
  order = 1003
  attributes = jsonencode({
    dtype      = "DISPLAY"
    type       = "VNC"
    resolution = "1920x1080"
    port       = 5900
    web_port   = 5901
    bind       = "0.0.0.0"
    wait       = false
    web        = false
  })
}
