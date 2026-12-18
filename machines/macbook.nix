# Home MacBook (Apple Silicon). nix-darwin module; Home Manager bits for this
# machine only go under home-manager.users.
{ user, ... }:

{
  home-manager.users.${user} = {
    my.shell = "zsh";

    # Carried over from the old ~/.zshrc. Remove lines as tools move to Nix.
    programs.zsh.initContent = ''
      export PATH="/opt/homebrew/opt/llvm/bin:$PATH:$HOME/go/bin"
      [ -r /opt/homebrew/opt/asdf/libexec/asdf.sh ] && . /opt/homebrew/opt/asdf/libexec/asdf.sh
      export GPG_TTY=$(tty)
    '';
  };
}
