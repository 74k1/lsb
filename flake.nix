{
  description = "ls(1) for Linux, written in Blood";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      bloodVersion = "0.0.23";
      targets = {
        aarch64-linux = {
          arch = "arm64";
          sha256 = "d91624e00ac7560d213b17b6e0e44bd147710971a15a4fbd6985bf6efb506d7e";
          lib = "/lib";
          triple = "aarch64-unknown-linux-musl";
        };
        x86_64-linux = {
          arch = "x86_64";
          sha256 = "22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a";
          lib = "/lib64";
          triple = "x86_64-unknown-linux-musl";
        };
      };
      forEachTarget =
        make: lib.mapAttrs (system: target: make nixpkgs.legacyPackages.${system} target) targets;
      blood = forEachTarget (
        pkgs: target:
        let
          archive = pkgs.fetchurl {
            url = "https://github.com/anomalyco/blood/releases/download/v${bloodVersion}/blood-${bloodVersion}-linux-${target.arch}.tar.gz";
            inherit (target) sha256;
          };
          compiler = pkgs.runCommand "blood-${bloodVersion}" { } ''
            mkdir -p $out
            tar -xzf ${archive} -C $out blood std-store
          '';
        in
        # Blood verifies the compiler image against std-store. Do not patch the ELF.
        # Bind each root directory: a build sandbox cannot create ${target.lib}.
        pkgs.writeShellScriptBin "blood" ''
          binds=()
          for dir in /*; do
            [ "$dir" = ${target.lib} ] || binds+=(--dev-bind "$dir" "$dir")
          done
          exec ${pkgs.bubblewrap}/bin/bwrap "''${binds[@]}" \
            --ro-bind ${pkgs.glibc}/lib ${target.lib} ${compiler}/blood "$@"
        ''
      );
      environment = pkgs: {
        BLOOD_CC = "${pkgs.clang}/bin/clang";
        BLOOD_MUSL_SYSROOT = pkgs.symlinkJoin {
          name = "musl-sysroot";
          paths = [
            pkgs.musl
            pkgs.musl.dev
          ];
        };
      };
    in
    {
      packages = forEachTarget (
        pkgs: target:
        let
          build = name: entry: pkgs.stdenvNoCC.mkDerivation {
            pname = if name == "tree" then "lsb-tree" else name;
            version = "0.1.0";
            src = lib.fileset.toSource {
              root = ./.;
              fileset = lib.fileset.fileFilter (file: file.hasExt "blood" || file.hasExt "scd") ./.;
            };
            nativeBuildInputs = [
              blood.${pkgs.stdenv.hostPlatform.system}
              pkgs.scdoc
            ];
            env = environment pkgs;
            # A static executable starts in half the time of a dynamic one.
            buildPhase = ''
              runHook preBuild
              ${lib.optionalString (target.arch == "arm64") ''
                export NIX_LDFLAGS_aarch64_unknown_linux_gnu+=" --section-ordering-file=${./startup.ld}"
              ''}
              HOME=$TMPDIR blood build lsb.${entry} --release --target ${target.triple} -o ./${name}
              scdoc < docs/lsb.1.scd > ${name}.1
              runHook postBuild
            '';
            doCheck = true;
            checkPhase = ''
              runHook preCheck
              HOME=$TMPDIR blood test
              runHook postCheck
            '';
            installPhase = ''
              runHook preInstall
              install -Dm755 ${name} -t $out/bin
              install -Dm644 ${name}.1 -t $out/share/man/man1
              runHook postInstall
            '';
            meta = {
              description = "ls(1) for Linux, written in Blood";
              license = lib.licenses.mit;
              mainProgram = name;
              platforms = lib.attrNames targets;
            };
          };
        in
        {
          default = build "lsb" "main";
          tree = build "tree" "tree.main";
        }
      );

      devShells = forEachTarget (
        pkgs: _: {
          default = pkgs.mkShellNoCC (
            {
              packages = [
                blood.${pkgs.stdenv.hostPlatform.system}
                pkgs.scdoc
              ];
            }
            // environment pkgs
          );
        }
      );
    };
}
