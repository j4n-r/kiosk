{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pyproject-build-systems = {
      url = "github:pyproject-nix/build-system-pkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      pyproject-nix,
      uv2nix,
      pyproject-build-systems,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      eachSystem =
        systems: f:
        builtins.foldl' (
          a: s: a // builtins.mapAttrs (k: v: (a.${k} or { }) // { ${s} = v; }) (f s)
        ) { } systems;
    in
    eachSystem systems (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        lib = nixpkgs.lib;
        pnpm = pkgs.pnpm_11;

        uvWorkspace = uv2nix.lib.workspace.loadWorkspace { workspaceRoot = ./backend; };
        overlay = uvWorkspace.mkPyprojectOverlay {
          sourcePreference = "wheel";
        };

        editableOverlay = uvWorkspace.mkEditablePyprojectOverlay {
          root = "$REPO_ROOT";
        };
        python = pkgs.python3;

        pythonSets =
          system:
          (pkgs.callPackage pyproject-nix.build.packages {
            inherit python;
          }).overrideScope
            (
              lib.composeManyExtensions [
                pyproject-build-systems.overlays.wheel
                overlay
              ]
            );

        pythonSet = (pythonSets system).overrideScope editableOverlay;
        virtualenv = pythonSet.mkVirtualEnv "backend" uvWorkspace.deps.all;

        backendEnv = (pythonSets system).mkVirtualEnv "backend" uvWorkspace.deps.default;
        backendTestEnv = (pythonSets system).mkVirtualEnv "backend-tests" uvWorkspace.deps.groups;

        backendPkg = pkgs.callPackage nix/backend.nix { inherit backendEnv backendTestEnv; };
        frontendPkg = pkgs.callPackage nix/frontend.nix { inherit pnpm; };

        shellOutputs = {
          default = pkgs.mkShell {
            packages = [
              virtualenv
              pnpm
              pkgs.typescript
              pkgs.uv
              pkgs.just
            ];
            env = {
              UV_NO_SYNC = "1";
              UV_PYTHON = pythonSet.python.interpreter;
              UV_PYTHON_DOWNLOADS = "never";
            };
            shellHook = ''
              unset PYTHONPATH
              export REPO_ROOT=$(git rev-parse --show-toplevel)
            '';
          };

        };

      in
      {
        packages = {
          frontend = frontendPkg.build;
          backend = backendPkg.build;
        };
        checks = {
          frontendBuild = frontendPkg.build;
          frontendTest = frontendPkg.test;
          backendBuild = backendPkg.build;
          backendTest = backendPkg.test;
          shell = shellOutputs.default;

        };
        devShells = {
          default = shellOutputs.default;
        };
      }
    );
}
