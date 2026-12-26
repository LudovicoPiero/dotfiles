{ pkgs, ... }:
{
  hm.programs.fish.shellAliases = {
    v = "nvim";
    c = "cd \"$NH_FLAKE\"";

    bb = "${pkgs.nh}/bin/nh os boot";
    bs = "${pkgs.nh}/bin/nh os switch";
    ncheck = "nix flake check \"$NH_FLAKE\"";

    l = "${pkgs.eza}/bin/eza --icons=always --git -l";
    t = "${pkgs.eza}/bin/eza --icons=always --git --tree";
    ls = "${pkgs.eza}/bin/eza --icons=always --git";
    la = "${pkgs.eza}/bin/eza --icons=always --git -a";
    ll = "${pkgs.eza}/bin/eza --icons=always --git -l";
    lt = "${pkgs.eza}/bin/eza --icons=always --git --tree";

    # Git shortcuts
    g = "git";
    ga = "git add";
    gaa = "git add --all";
    gb = "git branch";
    gc = "git commit -v";
    gcm = "git commit -m";
    gco = "git checkout";
    gd = "git diff";
    gf = "git fetch";
    gl = "git log --oneline --graph --decorate";
    gp = "git push";
    gpl = "git pull";
    gst = "git status";
  };
}
