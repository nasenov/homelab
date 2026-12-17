resource "unifi_site" "default" {
  description = "Default"
}

resource "unifi_setting" "this" {
  site = unifi_site.default.name

  ips = {
    advanced_filtering_preference = "manual"
    ips_mode                      = "ids"

    enabled_categories = [
      "botcc",
      "ciarmy",
      "compromised",
      "dark-web-blocker-list",
      "dshield",
      "emerging-activex",
      "emerging-attackresponse",
      "emerging-dns",
      "emerging-dos",
      "emerging-exploit",
      "emerging-ftp",
      "emerging-imap",
      "emerging-malware",
      "emerging-misc",
      "emerging-mobile",
      "emerging-netbios",
      "emerging-pop3",
      "emerging-rpc",
      "emerging-scan",
      "emerging-shellcode",
      "emerging-smtp",
      "emerging-snmp",
      "emerging-sql",
      "emerging-telnet",
      "emerging-tftp",
      "emerging-useragent",
      "emerging-voip",
      "emerging-webapps",
      "emerging-webclient",
      "emerging-webserver",
      "emerging-worm",
      "malicious-hosts",
      "tor"
    ]
  }
}

resource "unifi_content_filter" "adblock" {
  site       = unifi_site.default.name
  name       = "AdBlock"
  categories = ["ADVERTISEMENT"]

  network_ids = [
    unifi_network.default.id,
    unifi_network.servers.id,
    unifi_network.services.id,
    unifi_network.iot.id,
    unifi_network.trusted.id,
    unifi_network.guest.id,
    unifi_vpn_server.wireguard.id
  ]
}

resource "unifi_port_forward" "bittorrent" {
  site     = unifi_site.default.name
  name     = "bittorrent"
  enabled  = true
  protocol = "tcp_udp"
  logging  = false

  wan = {
    interface = "wan"
    port      = "50413"
  }

  forward = {
    ip   = "192.168.30.124"
    port = "50413"
  }
}

resource "unifi_port_forward" "cstrike" {
  site     = unifi_site.default.name
  name     = "cstrike"
  enabled  = true
  protocol = "tcp_udp"
  logging  = false

  wan = {
    interface = "wan"
    port      = "27015"
  }

  forward = {
    ip   = "192.168.30.125"
    port = "27015"
  }
}

resource "unifi_bgp" "this" {
  site             = unifi_site.default.name
  description      = "bgp"
  enabled          = true
  upload_file_name = "bgp.conf"
  config           = <<-FRR
    router bgp 64513
      bgp router-id 192.168.0.1
      no bgp ebgp-requires-policy

      neighbor k8s peer-group
      neighbor k8s remote-as 64514

      neighbor ${unifi_client.k8s_1.fixed_ip} peer-group k8s
      neighbor ${unifi_client.k8s_2.fixed_ip} peer-group k8s
      neighbor ${unifi_client.k8s_3.fixed_ip} peer-group k8s

      address-family ipv4 unicast
        maximum-paths 3
        neighbor k8s next-hop-self
        neighbor k8s soft-reconfiguration inbound
      exit-address-family
    exit
  FRR
}
