let
  package = name: builder: script: derivation {
    inherit name builder;
    system = "x86_64-linux";
    args = [ "-c" script ];
  };
  wrapper = package "wrapper" "/bin/sh"
    "printf '#!/bin/sh\nexec /bin/sh \"$@\"\n' > \"$out\"; /root/.nix-profile/bin/chmod +x \"$out\"";
  service = package "greeting" wrapper
    "echo 'echo hello from ValvaliaOS' > \"$out\"";
  generation = package "generation" "/bin/sh"
    "printf '%s\\n' ${wrapper} ${service} > \"$out\"";
in [ wrapper service generation ]
