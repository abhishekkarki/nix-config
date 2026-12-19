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
#   make vm/install NIXADDR=192.168.64.5   once: ERASES the disk, installs from the ISO
#   make vm/setup                          once, after the first boot
#   make vm/switch                         after each change on the Mac
#   make vm/ssh                            open a shell in the VM
# NIXADDR defaults to the `vm` entry in ~/.ssh/config; pass an IP until it exists.
NIXADDR ?= vm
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

.PHONY: vm/install vm/setup vm/copy vm/switch vm/ssh

vm/install: ## ERASES the VM disk and installs NixOS from the installer ISO
	@echo 'Log in as root with the password set in the installer (asked twice).'
	$(PACK) | $(SSH_ISO) 'rm -rf /root/nix-config && mkdir /root/nix-config && tar -C /root/nix-config --no-same-owner -xf -'
	@# The VM reboots at the end, which drops the connection (exit 255).
	$(SSH_ISO) 'bash /root/nix-config/vm/install.sh $(NIXDISK) $(NIXNAME)' || [ $$? -eq 255 ]
	@echo 'Next: stop the VM, clear its CD/DVD drive in UTM, start it, run make vm/setup.'

vm/setup: vm/switch ## First run after install: copy the repo in and apply it

vm/copy: ## Copy this checkout to ~/code/personal/nix-config in the VM (overwrites it)
	$(PACK) | $(SSH_VM) 'mkdir -p ~/$(VMREPO) && tar -C ~/$(VMREPO) -xf -'

vm/switch: vm/copy ## Copy, then apply the configuration inside the VM
	$(SSH_VM) 'cd ~/$(VMREPO) && NIXNAME=$(NIXNAME) ./update.sh'

vm/ssh: ## Open a shell in the VM
	$(SSH_VM)
