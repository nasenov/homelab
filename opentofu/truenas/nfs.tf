resource "truenas_dataset" "media" {
  name = "${truenas_pool.tank.name}/media"

  lifecycle {
    prevent_destroy = true
  }
}

resource "truenas_service" "nfs" {
  name    = "nfs"
  enabled = true
  running = true
}

resource "truenas_nfs_config" "this" {
  protocols     = ["NFSV4"]
  allow_nonroot = true
}

resource "truenas_nfs_share" "media" {
  path    = truenas_dataset.media.mountpoint
  enabled = true
}

resource "truenas_group" "k8s" {
  name = "k8s"
  gid  = 1000
}

resource "truenas_user" "k8s" {
  username          = "k8s"
  full_name         = "kubernetes"
  uid               = 1000
  group             = truenas_group.k8s.id
  home              = "/var/empty"
  shell             = "/usr/sbin/nologin"
  password_disabled = true
}
