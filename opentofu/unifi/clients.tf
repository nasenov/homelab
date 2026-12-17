resource "unifi_client" "truenas" {
  site     = unifi_site.default.name
  mac      = "c8:ff:bf:08:46:f8"
  fixed_ip = "192.168.20.15"
}

resource "unifi_client" "k8s_1" {
  site     = unifi_site.default.name
  mac      = "90:2e:16:d8:4d:b5"
  fixed_ip = "192.168.20.121"
}

resource "unifi_client" "k8s_2" {
  site     = unifi_site.default.name
  mac      = "90:2e:16:d8:53:90"
  fixed_ip = "192.168.20.122"
}

resource "unifi_client" "k8s_3" {
  site     = unifi_site.default.name
  mac      = "90:2e:16:87:09:05"
  fixed_ip = "192.168.20.123"
}

resource "unifi_client" "dongle_m_5344" {
  site     = unifi_site.default.name
  mac      = "70:4b:ca:f7:53:47"
  fixed_ip = "192.168.40.120"
}
