{ iosevka }:
iosevka.override {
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
}
