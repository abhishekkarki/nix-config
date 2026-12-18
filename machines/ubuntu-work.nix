# Work Ubuntu (x86_64), user creavoice. Standalone Home Manager module.
# Ubuntu and the employer setup own ~/.bashrc; we only hook into it.
{ ... }:

{
  my.shell = "bash-hook";
}
