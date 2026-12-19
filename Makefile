# Day-to-day entry points. Set NIXNAME to target another machine in machines/.
NIX := nix --extra-experimental-features 'nix-command flakes'

.PHONY: switch verify check update

switch: ## Apply this checkout to the current machine
	./update.sh

verify: ## Check the applied setup from a fresh login shell
	./verify.sh

check: ## Evaluate every machine and shell for every platform
	$(NIX) flake check --no-build --all-systems --no-update-lock-file

update: ## Move pinned inputs forward; review flake.lock, then make switch
	$(NIX) flake update
	git diff --stat -- flake.lock

# NixOS VM in UTM, driven from the Mac over SSH (see README, "NixOS VM").
#   make vm/bootstrap0 NIXADDR=192.168.64.5   once, against the installer ISO
#   make vm/bootstrap  NIXADDR=...            once, after the first boot
#   make vm/switch     NIXADDR=...            after each change on the Mac
NIXADDR ?=
NIXPORT ?= 22
NIXUSER ?= abhishek
NIXNAME ?= vm-utm
NIXDISK ?= /dev/vda
VMREPO  := code/personal/nix-config
SSH_VM  := ssh -p $(NIXPORT) -o StrictHostKeyChecking=accept-new $(NIXUSER)@$(NIXADDR)
# The installer's host key is temporary, so it is never saved.
SSH_ISO := ssh -p $(NIXPORT) -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no \
	-o PubkeyAuthentication=no root@$(NIXADDR)
# Tracked and staged files plus .git, without macOS ._ metadata files.
PACK    := COPYFILE_DISABLE=1 tar -cf - --exclude ./result .

.PHONY: vm/need-addr vm/bootstrap0 vm/bootstrap vm/copy vm/switch vm/ssh

vm/need-addr:
	@test -n "$(NIXADDR)" || { echo 'Set NIXADDR to the VM IP (run `ip -4 addr` in the VM).'; exit 1; }

vm/bootstrap0: vm/need-addr ## ERASES the VM disk and installs NixOS from the ISO
	@echo 'Enter the root password you set in the installer (twice).'
	$(PACK) | $(SSH_ISO) 'rm -rf /root/nix-config && mkdir /root/nix-config && tar -C /root/nix-config --no-same-owner -xf -'
	$(SSH_ISO) 'bash /root/nix-config/vm/install.sh $(NIXDISK) $(NIXNAME)'

vm/bootstrap: vm/switch ## First run after install: copy the repo and apply it

vm/copy: vm/need-addr ## Copy this checkout to ~/code/personal/nix-config in the VM (overwrites it)
	$(PACK) | $(SSH_VM) 'mkdir -p ~/$(VMREPO) && tar -C ~/$(VMREPO) -xf -'

vm/switch: vm/copy ## Copy, then apply the configuration inside the VM
	$(SSH_VM) 'cd ~/$(VMREPO) && NIXNAME=$(NIXNAME) ./update.sh'

vm/ssh: vm/need-addr ## Open a shell in the VM
	$(SSH_VM)
