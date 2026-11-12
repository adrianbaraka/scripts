# Server setup with Ansible

Playbooks for provisioning a fresh Debian server: create an admin user, personalize the shell, then harden SSH.

## Setup

Copy each example file, drop the `.example` suffix, and fill in the values. The real files are gitignored.

| Example                                   | Purpose                                   |
| ----------------------------------------- | ----------------------------------------- |
| `hosts.ini.example`                       | Hosts to manage                           |
| `group_vars/all/main.yaml.example`        | Shared values (admin username)            |
| `group_vars/personal/main.yaml.example`   | Public SSH key for the `personal` group   |
| `group_vars/production/main.yaml.example` | Public SSH key for the `production` group |

```bash
for f in hosts.ini.example group_vars/*/main.yaml.example; do cp -n "$f" "${f%.example}"; done
```

For a brand new server that only has a root password, put it in `hosts.ini` as `ansible_password=...` and **remove it after init**.

## Before you start

Open two root terminals (or sessions) to each server and keep them open until hardening is verified. If a play locks you out, you still have a way in.

## Run order

### 1. Init

```bash
ansible-playbook -i hosts.ini init.yaml
```

Creates the admin user, grants sudo, and installs your public key in its `authorized_keys`.

Then add an entry to `~/.ssh/config`. The `Host` value must match the `ansible_host` in `hosts.ini`:

```
Host 192.0.2.10
    User myuser
    IdentityFile ~/.ssh/id_ed25519_example
    IdentitiesOnly yes
```

**Verify you can log in as the new user with the key, not a password, before continuing.** If you can't, stop and fix it.

```bash
ssh -o PasswordAuthentication=no 192.0.2.10
```

Remove `ansible_password` from `hosts.ini` once this works.

### 2. Personalize

```bash
ansible-playbook -i hosts.ini personalize.yaml
```

Sets up bash config, htop, and other personal preferences.

### 3. Hardening

```bash
ansible-playbook -i hosts.ini hardening.yaml
```

Hardens SSH, configures UFW to allow only port 22, and enables fail2ban.

### 4. Tailscale (manual)

Log in to Tailscale on each host once. Run this over SSH as the admin user and open the URL it prints:

```bash
sudo tailscale up
```

Confirm it has an address with `tailscale ip -4`. The next playbook stops with a clear message if this step was skipped.

### 5. Monitoring

```bash
ansible-galaxy collection install community.docker
ansible-playbook -i hosts.ini monitoring.yaml
```

Installs Docker, then starts the Beszel agent in `/opt/beszel`. It prompts for the hub public key (in the hub: Add System, copy the Public Key). It writes `keys.txt` and a `.env` containing the host's Tailscale IP, and opens port 45876 on `tailscale0` in UFW so the hub can reach the agent.


## TODO

- Delete any other user created by the image (e.g. the default one)
- Delete rules added to `sshd_config` and `sudoers.d` during init
