{ iosevka }:
(iosevka.override {
  privateBuildPlan = {
    family = "Iosevka q";
    spacing = "term";
    serifs = "sans";
    noCvSs = true;
    exportGlyphNames = true;

    variants = {
      inherits = "ss14";
      design = {
        underscore = "low";
        brace = "curly-flat-boundary";
        dollar = "open";
      };
    };

    ligations.inherits = "dlig";
  };
  set = "q";
}).overrideAttrs
  (old: {
    # Pass the target to Iosevka after npm's argument separator.
    buildPhase =
      builtins.replaceStrings [ ''--targets ttf::"$pname" --'' ] [ ''-- ttf::"$pname"'' ]
        old.buildPhase;
  })
