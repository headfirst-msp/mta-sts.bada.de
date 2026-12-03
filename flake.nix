{
  description = "MTA-STS policy site of bada.de: dev shell from nixified/nix-base and a check of the policy file";

  inputs = {
    nix-base.url = "git+ssh://forgejo@git.headfirst.cloud/nixified/nix-base";
    # nixpkgs and flake-parts come from nix-base: one pin for the repository, moved only by updating nix-base.
    nixpkgs.follows = "nix-base/nixpkgs";
    flake-parts.follows = "nix-base/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.nix-base.flakeModules.default ];

      perSystem =
        { pkgs, ... }:
        {
          headfirst.devShell.packages = [
            pkgs.git
            pkgs.python3
          ];

          checks.mta-sts-policy =
            pkgs.runCommand "mta-sts-policy" { nativeBuildInputs = [ pkgs.python3 ]; }
              ''
                python3 -I ${./scripts/check-mta-sts-policy.py} ${./. + "/.well-known/mta-sts.txt"}
                touch $out
              '';

          pre-commit.settings.hooks.markdownlint.excludes = [
            # Third-party skills keep their upstream formatting so updates stay diffable (see .agents/skills/THIRD_PARTY.md).
            "^\\.agents/skills/(verification-before-completion|systematic-debugging|test-driven-development|receiving-code-review|grilling)/"
            # The PR template is a form text, not a document: it does not start with a heading.
            "^\\.forgejo/pull_request_template\\.md$"
          ];
        };
    };
}
