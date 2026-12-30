<div align="center">

[![Discord](https://img.shields.io/discord/673534664354430999?label&logo=discord&logoColor=white&color=blue)](https://discord.gg/home-operations)&nbsp;&nbsp;
[![Talos](https://kromgo.nasenov.dev/badges/talos_version)](https://talos.dev)&nbsp;&nbsp;
[![Kubernetes](https://kromgo.nasenov.dev/badges/kubernetes_version)](https://kubernetes.io)&nbsp;&nbsp;
[![Flux](https://kromgo.nasenov.dev/badges/flux_version)](https://fluxcd.io)&nbsp;&nbsp;
[![Renovate](https://img.shields.io/badge/Renovate-Mend-blue?logo=renovate)](https://github.com/apps/renovate)

</div>

<div align="center">

[![Age](https://kromgo.nasenov.dev/badges/cluster_birth_age)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![Uptime](https://kromgo.nasenov.dev/badges/cluster_uptime_age)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![Nodes](https://kromgo.nasenov.dev/badges/cluster_node_count)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![Pods](https://kromgo.nasenov.dev/badges/cluster_pod_count)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![CPU](https://kromgo.nasenov.dev/badges/cluster_cpu_usage)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![Memory](https://kromgo.nasenov.dev/badges/cluster_memory_usage)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![Power](https://kromgo.nasenov.dev/badges/cluster_power_usage)](https://github.com/home-operations/kromgo)&nbsp;&nbsp;
[![Alerts](https://kromgo.nasenov.dev/badges/cluster_alert_count)](https://github.com/home-operations/kromgo)

</div>

---

## <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/1f4a1/512.gif" alt="💡" width="20" height="20"> Overview

This is a monorepo for my home infrastructure and Kubernetes cluster. I try to follow Infrastructure as Code (IaC) and GitOps practices. I use [Talos](https://www.talos.dev), [Kubernetes](https://kubernetes.io/), [Flux](https://github.com/fluxcd/flux2), [OpenTofu](https://opentofu.org), [Renovate](https://github.com/renovatebot/renovate), and [GitHub Actions](https://github.com/features/actions) as my main tools.

---

## <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/1f331/512.gif" alt="🌱" width="20" height="20"> Kubernetes

I deploy my Kubernetes cluster with [Talos](https://www.talos.dev). This is a semi-hyper-converged cluster: workloads and block storage share the resources of my nodes. A separate server with ZFS provides NFS/SMB shares, bulk file storage and backups.

### Core Components

- Networking: [cilium](https://github.com/cilium/cilium) provides eBPF-based networking, and [envoy-gateway](https://github.com/envoyproxy/gateway) routes HTTP traffic to my applications with the Gateway API. [cloudflared](https://github.com/cloudflare/cloudflared) sends public traffic through a Cloudflare tunnel, and [external-dns](https://github.com/kubernetes-sigs/external-dns) keeps DNS records in sync automatically.
- Security and secrets: [cert-manager](https://github.com/cert-manager/cert-manager) manages the SSL/TLS certificates. For secrets, I use [external-secrets](https://github.com/external-secrets/external-secrets) with [Bitwarden Secrets Manager](https://bitwarden.com/products/secrets-manager) to inject secrets into Kubernetes.
- Storage and data protection: [rook](https://github.com/rook/rook) provides distributed storage for persistent volumes, and [volsync](https://github.com/backube/volsync) handles the backups and restores. [spegel](https://github.com/spegel-org/spegel) runs a stateless OCI image mirror inside the cluster.

### GitOps

[Flux](https://github.com/fluxcd/flux2) watches my [kubernetes](./kubernetes/) folder (see Directories below) and makes the changes to my cluster based on the state of my Git repository.

Flux searches the `kubernetes/apps` folder recursively. In each directory, it stops at the top-level `kustomization.yaml` and applies all the resources that it lists. That `kustomization.yaml` usually has only a namespace resource and one or more Flux kustomizations (`ks.yaml`). Each Flux kustomization then applies a `HelmRelease` or other resources of the application.

[Renovate](https://github.com/renovatebot/renovate) watches my entire repository for dependency updates. For each update, it creates a PR automatically. After a PR merges, Flux applies the changes to my cluster.

### Directories

This Git repository contains the following directories under [Kubernetes](./kubernetes/).

```sh
📁 kubernetes
├── 📁 apps       # applications
├── 📁 bootstrap  # bootstrap configuration
├── 📁 components # reusable kustomize components
```

### Flux Workflow

This is a high-level look at how Flux deploys my applications, including their dependencies. A `Kustomization` can depend on other `Kustomization` resources. Flux applies a `Kustomization` only after each of its dependencies is healthy. The diagram below shows how `audiobookshelf` waits for `rook-ceph-cluster` to be installed and healthy before deploying or upgrading.

<details>
  <summary>Click to see a high-level architecture diagram</summary>

```mermaid
graph LR
    classDef kustom fill:#43A047,stroke:#2E7D32,stroke-width:3px,color:#fff,font-weight:bold,rx:10,ry:10
    classDef helm fill:#1976D2,stroke:#0D47A1,stroke-width:3px,color:#fff,font-weight:bold,rx:10,ry:10

    A["📦 Kustomization<br/>rook-ceph"]:::kustom
    B["📦 Kustomization<br/>rook-ceph-cluster"]:::kustom
    C["🎯 HelmRelease<br/>rook-ceph"]:::helm
    D["🎯 HelmRelease<br/>rook-ceph-cluster"]:::helm
    E["📦 Kustomization<br/>audiobookshelf"]:::kustom
    F["🎯 HelmRelease<br/>audiobookshelf"]:::helm

    A -->|Creates| C
    B -->|Creates| D
    B -.->|Depends on| A
    E -->|Creates| F
    E -.->|Depends on| B
```

</details>

---

## <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/1f636_200d_1f32b_fe0f/512.gif" alt="😶" width="20" height="20"> Cloud Dependencies

Most of my infrastructure and workloads are self-hosted, but I rely on the cloud for some key parts of my setup.

| Service                                                                     | Use                                                           | Cost          |
| --------------------------------------------------------------------------- | ------------------------------------------------------------- | ------------- |
| [Bitwarden Secrets Manager](https://bitwarden.com/products/secrets-manager) | Secrets with [External Secrets](https://external-secrets.io/) | Free          |
| [Cloudflare](https://cloudflare.com/)                                       | Domain, R2 and Tunnel                                         | ~$12/yr       |
| [Discord](https://discord.com/)                                             | Alerts and Notifications                                      | Free          |
| [GitHub](https://github.com/)                                               | GitHub Actions                                                | Free          |
| [Let's Encrypt](https://letsencrypt.org/)                                   | TLS certificates                                              | Free          |
| [Mend Renovate](https://github.com/apps/renovate)                           | Renovate runner                                               | Free          |
| [SMTP2GO](https://www.smtp2go.com/)                                         | Outbound email                                                | Free          |
|                                                                             |                                                               | Total: ~$1/mo |

---

## <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/1f30e/512.gif" alt="🌎" width="20" height="20"> DNS

Two instances of [ExternalDNS](https://github.com/kubernetes-sigs/external-dns) run in my cluster. One syncs private DNS records to my `UniFi Cloud Gateway Ultra` with the [ExternalDNS webhook provider for UniFi](https://github.com/home-operations/external-dns-unifi-webhook). The other syncs public DNS records to `Cloudflare`. The `HTTPRoute` of an application attaches to one of two gateways: `envoy-internal` or `envoy-external`. The UniFi instance creates a private record for every route. The Cloudflare instance creates a public record only for the routes on `envoy-external`.

---

## <img src="https://fonts.gstatic.com/s/e/notoemoji/latest/2699_fe0f/512.gif" alt="⚙" width="20" height="20"> Hardware

| Device                    | Num | OS Disk Size | Data Disk Size                           | RAM  | OS      | Function   |
| ------------------------- | --- | ------------ | ---------------------------------------- | ---- | ------- | ---------- |
| Lenovo m90q i5-10500T     | 3   | 256GB NVMe   | 500GB SSD (local) / 1TB NVMe (rook-ceph) | 32GB | Talos   | Kubernetes |
| Aoostar WTR PRO 5825U     | 1   | 512GB NVMe   | 2x2TB SSD                                | 16GB | TrueNAS | NAS        |
| UniFi Cloud Gateway Ultra | 1   | -            | -                                        | -    | -       | Router     |
| UniFi Switch Lite 8 PoE   | 1   | -            | -                                        | -    | -       | Switch     |
| UniFi U7 Lite             | 1   | -            | -                                        | -    | -       | AP         |
