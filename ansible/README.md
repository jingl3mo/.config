# Proxmox rclone backup mount

This playbook runs on a controller and configures one Debian-based Proxmox VE
host over SSH. Ansible does not need to be installed on the Proxmox host.

## Prepare the controller

Install Ansible using the controller's package manager. Clone this repository
on the controller and run the following commands from the repository root.

Create an inventory from the example and edit it with the Proxmox host's
address and the SSH user/key that can become root:

```sh
cp ansible/inventory.ini.example ansible/inventory.ini
```

Configure the rclone remote on the controller. The remote name must be `proton`
to match the default playbook variables. Confirm the remote works before
deploying:

```sh
rclone config
rclone lsd proton:
```

By default, the playbook copies the controller's
`~/.config/rclone/rclone.conf` to `/root/.config/rclone/rclone.conf` on the
Proxmox host. The config contains credentials; keep it out of Git. Override
`rclone_config_source` in `ansible/group_vars/all.yml` or with `-e` if your
controller uses a different config path.

## Check and run

Test SSH and validate the playbook before applying changes:

```sh
ansible proxmox -m ansible.builtin.ping
ansible-playbook ansible/playbooks/proxmox-network-drive.yml --syntax-check
ansible-playbook ansible/playbooks/proxmox-network-drive.yml --check --diff
```

Then apply it:

```sh
ansible-playbook ansible/playbooks/proxmox-network-drive.yml
```

The playbook installs rclone and FUSE, copies the controller's rclone config
with root-only permissions, starts a foreground rclone mount under systemd,
and registers the mount as Proxmox directory storage with backup content.
Proxmox is told to use the storage only while the mountpoint is mounted.

The rclone VFS cache is stored under `/var/cache/rclone`; ensure the Proxmox
host has enough local space for the cache. Verify a backup and restore before
relying on a cloud-backed mount for production backups.
