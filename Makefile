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
