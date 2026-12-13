{ args }:
let
  curve =
    name: x1: y1: x2: y2:
    args name {
      type = "bezier";
      points = [
        [
          x1
          y1
        ]
        [
          x2
          y2
        ]
      ];
    };
  animation = leaf: speed: bezier: {
    inherit leaf speed bezier;
    enabled = true;
  };

in
{
  curve = [
    (curve "easeOutQuint" 0.23 1 0.32 1)
    (curve "almostLinear" 0.5 0.5 0.75 1)
    (curve "quick" 0.15 0 0.1 1)
  ];

  animation = [
    (animation "global" 10 "default")
    (animation "border" 5.39 "easeOutQuint")
    (animation "windows" 4.79 "easeOutQuint")
    (animation "windowsIn" 4.1 "easeOutQuint" // { style = "popin 87%"; })
    (animation "windowsOut" 1.49 "quick" // { style = "popin 87%"; })
    (animation "fade" 3.03 "quick")
    (animation "workspaces" 1.94 "almostLinear" // { style = "fade"; })
  ];

}
