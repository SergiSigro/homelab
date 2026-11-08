# Homelab — Infrastructure as Code

A personal homelab running on **Proxmox VE**, provisioned with **Terraform** and configured with **Ansible**.

The goal of this project is to learn and apply Infrastructure as Code (IaC) practices to a real self-hosted environment: repeatable infrastructure provisioning, reusable Terraform modules, idempotent Ansible roles, and service monitoring.

> **Project status:** Work in progress. LXC provisioning and Ansible SSH connectivity have been tested; service installation and monitoring integrations are being built out. The topology below represents the intended lab configuration, not a claim that every service is fully configured.

## Architecture

```mermaid
flowchart LR
    subgraph Workstation["Control node — Windows + Ubuntu WSL2"]
        TF["Terraform"]
        AN["Ansible"]
    end

    subgraph Proxmox["Proxmox VE — 192.168.1.50"]
        API["Proxmox API"]
        TEST["LXC 100 — terraform-test<br/>DHCP · Debian 12"]
        PI["LXC 101 — Pi-hole<br/>192.168.1.60 · DNS"]
        GF["LXC 102 — Grafana<br/>192.168.1.61 · Dashboards"]
        PM["LXC 103 — Prometheus<br/>192.168.1.62 · Metrics"]
    end

    LAN["Home LAN<br/>192.168.1.0/24<br/>Gateway: 192.168.1.1"]

    TF -->|"Proxmox API: provision LXCs"| API
    API --> TEST
    API --> PI
    API --> GF
    API --> PM

    AN -->|"SSH: configure"| TEST
    AN -->|"SSH: configure"| PI
    AN -->|"SSH: configure"| GF
    AN -->|"SSH: configure"| PM

    LAN -.->|"DNS queries — once enabled"| PI
    GF -.->|"Prometheus data source — planned"| PM
    PM -.->|"Metrics scraping — planned"| TEST
    PM -.->|"Metrics scraping — planned"| PI
    PM -.->|"Metrics scraping — planned"| GF
```

**Responsibility split:** Terraform manages Proxmox infrastructure; Ansible installs packages, configures services, and maintains the desired operating-system state. Dotted arrows indicate integrations that may still require configuration.

## Services

| ID | Host | Address | Role | Status |
| --- | --- | --- | --- | --- |
| 100 | `terraform-test` | DHCP | Sandbox for testing Terraform and Ansible | Created and SSH-tested |
| 101 | `pihole` | `192.168.1.60` | Local DNS and ad blocking | LXC provisioned; app configuration in progress |
| 102 | `grafana` | `192.168.1.61` | Dashboards and visualization | LXC provisioned; app configuration in progress |
| 103 | `prometheus` | `192.168.1.62` | Monitoring and time-series metrics | LXC provisioned; app configuration in progress |

Additional services planned for later: **Homepage**, **Vaultwarden**, and **Jellyfin**. Those may run inside a dedicated VM with Docker, depending on isolation, storage, and hardware requirements.

## Tech stack

- **Hypervisor:** Proxmox VE
- **Infrastructure:** Terraform, using the [`bpg/proxmox`](https://registry.terraform.io/providers/bpg/proxmox/latest/docs) provider
- **Configuration management:** Ansible (roles, playbooks, inventory)
- **Guest systems:** Debian 12 LXC containers
- **Control node:** Windows with Ubuntu on WSL2
- **Access:** Proxmox API tokens for Terraform; SSH keys for Ansible

## Repository structure

```text
homelab/
├── terraform/
│   ├── main.tf                 # LXC module instances
│   ├── providers.tf            # Proxmox provider configuration
│   ├── variables.tf            # Input variables
│   ├── outputs.tf              # Infrastructure outputs
│   ├── moved.tf                # State-safe refactoring, if needed
│   └── modules/
│       └── lxc/
│           ├── main.tf         # Reusable Proxmox LXC resource
│           ├── variables.tf    # LXC module inputs
│           └── outputs.tf      # LXC module outputs
├── ansible/
│   ├── inventory.ini           # Lab hosts and groups
│   ├── bootstrap.yml           # Basic host configuration
│   ├── site.yml                # Service deployment playbook
│   └── roles/
│       ├── common/
│       ├── pihole/
│       ├── prometheus/
│       └── grafana/
├── .gitignore
└── README.md
```

*This is the target layout during the ongoing refactor; the published repository may lag behind local changes.*

## Getting started

### Prerequisites

- A working Proxmox VE node with networking and storage configured.
- A Debian 12 LXC template available under Proxmox CT Templates.
- Terraform installed on your control machine.
- Ansible installed on Linux or WSL2.
- A Proxmox API token with the permissions required to manage the lab resources.
- An SSH key pair, with the **public** key passed to Terraform.

Review the Terraform variables, storage IDs, Proxmox node name, SSH public-key paths, VMIDs, and IP allocations before deploying. **The `192.168.1.60–62` addresses are lab-specific and must be verified as free and outside the router's dynamic DHCP allocation range (or reserved).**

### 1. Provision infrastructure with Terraform

Run from the `terraform/` directory:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Inspect the plan carefully before applying it, particularly if it proposes **replacing** or **destroying** a container. Terraform's state tracks which Proxmox resources it manages.

### 2. Check connectivity with Ansible

Run from the `ansible/` directory in Ubuntu WSL2:

```bash
ansible -i inventory.ini all -m ansible.builtin.ping
```

The inventory must point to the actual LXC addresses and use an SSH identity authorized on each host. If the key has a passphrase, `ssh-agent` can be used to unlock it for the session.

### 3. Configure services with Ansible

```bash
ansible-playbook -i inventory.ini site.yml --syntax-check
ansible-playbook -i inventory.ini site.yml
```

Ansible roles provide reusable service configuration. Running the playbook again should generally result in no changes when the desired state is already satisfied; occasional package-cache or service changes may still be reported.

## Access points

Once each service has been installed and verified:

| Service | Local URL |
| --- | --- |
| Pi-hole | `http://192.168.1.60/admin/` |
| Grafana | `http://192.168.1.61:3000/` |
| Prometheus | `http://192.168.1.62:9090/` |

These are private LAN addresses, not public endpoints. The links will not work until the respective services are running and reachable.

## Design decisions

- **Reusable Terraform module:** Each LXC is instantiated from one module with parameters such as hostname, VMID, CPU, memory, disk size, IP, and SSH keys.
- **One LXC per initial service:** Keeps the monitoring and DNS components isolated and easy to understand.
- **Ansible roles instead of manual installation:** Makes system configuration repeatable and easier to extend.
- **Separate provisioning and configuration:** Terraform creates resources; Ansible manages software inside them.
- **No router-wide DNS switch during setup:** Pi-hole is tested locally before it becomes the DNS resolver for other devices.

## Security and operations

- Do not commit Terraform state files, `.tfvars` containing credentials, private SSH keys, or other secrets.
- Use least-privilege Proxmox API credentials and review `terraform plan` before applying.
- Keep administrative interfaces on a trusted network; add HTTPS and access controls as the lab matures.
- Back up persistent service data separately from the IaC source code.
- Avoid reusing real password-vault credentials in an experimental setup.
- Do not run `terraform destroy` unless you intend to remove the managed infrastructure and have checked backups.

## License

Distributed under the [MIT License](LICENSE).
