# Keep the host kubectl client matched to the cluster.
{ pkgs }: [ pkgs.kind pkgs.kubernetes-helm ]

