# Preferred Environment

**This README contains important information; please read it in its entirety
before running the playbook.**

These Ansible roles aim to harden Linux, improve system performance, and set up
my preferred user environment.

Its scripts, functions, aliases and packages are ones that I find useful and
enjoy having on any machine I regularly use.

While the repository is *intended* to be portable across Linux distributions,
this should not be assumed. The roles are written for, and tested on, Debian
(bookworm/trixie). The `packages` role also supports MacOS via Homebrew.

## Requirements

* `ansible-core` (installed via `pip install ./ansible`)
* `ansible-lint` (optional; installed via `pip install ./ansible[test]`)

## Usage

Install the collections, then run a playbook from this directory:

```sh
ansible-galaxy collection install -r requirements.yml
ansible-playbook playbooks/security.yml
```

Playbooks:

* `playbooks/localhost/environment.yml`
* `playbooks/performance.yml`
* `playbooks/security.yml`

## Collection Overview

This playbook consists of three collections:

* [caseysparkz.environment][ce]
* [caseysparkz.performance][cp]
* [caseysparkz.security][cs]

Further information on each collection's roles can be found in the corresponding
directory's README.

### Environment

The largest collection in this playbook, and the least relevant for people who
are not me.

This collection sets up my preferred user environments and configuration files
for Bash, Git, GnuPG, Gnu Screen, SSH, Vim, etc.

**NB:** If you intend to use this collection, first ensure that the git
submodules are initialized and up-to-date:

```sh
git submodule sync --init --recursive
```

Roles:

* [caseysparkz.environment.bash][ceb] Configures `bash` to my preference.
* [caseysparkz.environment.dotfiles][ced] Loads my dotfiles.
* [caseysparkz.environment.filesystem][cef] Sets up my home directory.
* [caseysparkz.environment.git][ceg] Configures `git` to my liking.
* [caseysparkz.environment.gnupg][cegn] Configures `gnupg`. Loads public keys,
  agent config, etc.
* [caseysparkz.environment.packages][cep] Installs system packages I like
  to have.
* [caseysparkz.environment.screen][ces] Configures Gnu `screen` to
  my preference.
* [caseysparkz.environment.scripts][cesc] Installs personal
  scripts (`sh`/`python`).
* [caseysparkz.environment.ssh][cesh] Sets up `~/.ssh/`.
* [caseysparkz.environment.vim][cev] Configures `vim` to my preference.

### Security

This playbook makes **significant** changes to kernel, grub, sysctl, filesystem
modes, system services.
It also removes system crash reporters and enables unattended upgrades for
_`security` packages only_.

Read and understand the tasks before running. Similarly: don't hold a lit
firework in your hand, wait an hour after eating to go swimming, and wear your
sunscreen.

Roles:

* [caseysparkz.security.auditd][csa]
* [caseysparkz.security.defaultdeny][csd] (not included
  in `caseysparkz.security.all`)
* [caseysparkz.security.disablecrashreporters][csdc]
* [caseysparkz.security.fail2ban][csf]
* [caseysparkz.security.faillock][csfl]
* [caseysparkz.security.kernel][csk]
* [caseysparkz.security.passwords][csp]
* [caseysparkz.security.privilegeescalation][cspr]
* [caseysparkz.security.ssh][css]
* [caseysparkz.security.ulimit][csu]
* [caseysparkz.security.unattendedupgrades][csup]

### Performance

Presently the smallest collection. Enables the fstrim timer, IO schedulers, and
zswap.

Roles:

* [caseysparkz.performance.filesystem][cpf]
* [caseysparkz.performance.ioscheduler][cpi]
* [caseysparkz.performance.zswap][cpz]

<!-- Links -->
[ce]: ./collections/caseysparkz/environment/README.md
[ceb]: ./collections/caseysparkz/environment/roles/bash/README.md)
[ced]: ./collections/caseysparkz/environment/roles/dotfiles/README.md
[cef]: ./collections/caseysparkz/environment/roles/filesystem/README.md
[ceg]: ./collections/caseysparkz/environment/roles/git/README.md
[cegn]: ./collections/caseysparkz/environment/roles/gnupg/README.md
[cep]: ./collections/caseysparkz/environment/roles/packages/README.md
[ces]: ./collections/caseysparkz/environment/roles/screen/README.md
[cesc]: ./collections/caseysparkz/environment/roles/scripts/README.md
[cesh]: ./collections/caseysparkz/environment/roles/ssh/README.md
[cev]: ./collections/caseysparkz/environment/roles/vim/README.md
[cp]: ./collections/caseysparkz/performance/README.md
[cpf]: ./collections/caseysparkz/performance/roles/filesystem/README.md
[cpi]: ./collections/caseysparkz/performance/roles/ioscheduler/README.md
[cpz]: ./collections/caseysparkz/performance/roles/zswap/README.md
[cs]: ./collections/caseysparkz/security/README.md
[csa]: ./collections/caseysparkz/security/roles/auditd/README.md
[csd]: ./collections/caseysparkz/security/defaultdeny/README.md
[csdc]: ./collections/caseysparkz/security/roles/disablecrashreporters/README.md
[csf]: ./collections/caseysparkz/security/roles/fail2ban/README.md
[csfl]: ./collections/caseysparkz/security/roles/faillock/README.md
[csk]: ./collections/caseysparkz/security/roles/kernel/README.md
[csp]: ./collections/caseysparkz/security/roles/passwords/README.md
[cspr]: ./collections/caseysparkz/security/roles/privilegeescalation/README.md
[css]: ./collections/caseysparkz/security/roles/ssh/README.md
[csu]: ./collections/caseysparkz/security/roles/ulimit/README.md
[csup]: ./collections/caseysparkz/security/roles/unattendedupgrades/README.md
