{ inputs, callPackage, fetchgit, fetchurl, pkgs, unstable, ... }:

let
  inherit (inputs) helpers;
  inherit (builtins) readFile;

in rec {
  minecraft-current = minecraft-server_26_4_1;

  minecraft-server_26_4_1 = let jre = pkgs.jdk25_headless;
  in pkgs.minecraft-server.overrideAttrs (oldAttrs: {
    version = "26.4.1";
    src = fetchurl {
      url =
        "https://piston-data.mojang.com/v1/objects/20079a472e74225dc17f924ae69eb7710b372f58/server.jar";
      # Mojang names objects by the jar's SHA-1.
      hash = "sha1-IAeaRy50Il3Bf5JK5p63cQs3L1g=";
    };
    nativeBuildInputs = [ pkgs.makeWrapper ];
    installPhase = ''
      mkdir -p $out/{bin,lib/minecraft}
      cp -v $src $out/lib/minecraft/server.jar

      makeWrapper ${jre}/bin/java $out/bin/minecraft-server \
        --append-flags "-jar $out/lib/minecraft/server.jar nogui"
    '';
  });

  inherit (unstable) heimdal;

  postgresql_15_gssapi = pkgs.postgresql_15.overrideAttrs (oldAttrs: {
    configureFlags = oldAttrs.configureFlags ++ [ "--with-gssapi" ];
    buildInputs = oldAttrs.buildInputs ++ [ pkgs.krb5 ];
  });

  hll2380dw-cups = callPackage ./pkgs/hll2380dw-cups.nix { };

  hll2380dw-lpr = callPackage ./pkgs/hll2380dw-lp.nix { };

  openttd-data = fetchgit {
    url = "https://fudo.dev/public/openttd-data.git";
    rev = "5b7dd0ca9014e642e1f2d0aa3154b5da869911d3";
    sha256 = "061k0f0jgm5k81djslb172xk0wkis0m878izgisyj2qgg3wf1awh";
  };

  lz4json = callPackage ./pkgs/lz4json.nix { };

  tesla-auth = callPackage ./pkgs/tesla-auth.nix { };

  waylandcraft = callPackage ./pkgs/waylandcraft.nix { };

  # Upstream MCreator only ships NeoForge generators. Forge and Fabric are
  # third-party plugins; both are built from source and wired into the mcreator
  # package below. They are pinned to the MCreator series they were released
  # for -- bump them together with mcreator, or MCreator will load neither.
  mcreator-generator-forge-1_20_1 =
    callPackage ./pkgs/mcreator-generator-plugin.nix {
      pname = "mcreator-generator-forge-1.20.1";
      version = "1.7";
      owner = "Spectrall368";
      repo = "Generator-Forge-1.20.1";
      rev = "V1.7";
      hash = "sha256-QB9LNVcl4JnIYIK59g10vOATWFJKEy8CKpsQAqu6cG8=";
      mcVersion = "1.20.1";
      mcreatorVersion = "2026.2";
      pluginVersion = "1.7";
      description =
        "Minecraft Forge 1.20.1 mod, data pack and resource pack generator for MCreator";
      homepage =
        "https://mcreator.net/plugin/120166/minecraft-forge-1201-generator";
    };

  mcreator-generator-fabric-26_1_2 =
    callPackage ./pkgs/mcreator-generator-plugin.nix {
      pname = "mcreator-generator-fabric-26.1.2";
      version = "2026.2-2.8";
      owner = "Goldorion";
      repo = "Fabric-Generator-MCreator";
      rev = "26.1.2-2026.2-2.8";
      hash = "sha256-5vxaGwACfcGSz4ge8oI82PpGk+4kOTmUiJkh8kKNsc8=";
      mcVersion = "26.1.2";
      mcreatorVersion = "2026.2";
      pluginVersion = "2026.2-2.8";
      description = "Minecraft Fabric 26.1.2 generator for MCreator";
      homepage = "https://github.com/Goldorion/Fabric-Generator-MCreator";
    };

  mcreator = callPackage ./pkgs/mcreator.nix {
    extraPlugins = [
      mcreator-generator-forge-1_20_1
      mcreator-generator-fabric-26_1_2
    ];
  };

  kdcMergePrincipals = helpers.lib.writeRubyApplication {
    name = "kdc-merge-principals";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/kdc-merge-principals.rb;
  };

  generateHostSshKeys = helpers.lib.writeRubyApplication {
    name = "generate-host-ssh-keys";
    inherit pkgs;
    runtimeInputs = [ pkgs.openssh ];
    text = readFile ./static/generate-host-ssh-keys.rb;
  };

  initializeKerberosRealm = helpers.lib.writeRubyApplication {
    name = "initialize-kerberos-realm";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/initialize-kerberos-realm.rb;
  };

  instantiateKerberosRealm = helpers.lib.writeRubyApplication {
    name = "instantiate-kerberos-realm";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/instantiate-kerberos-realm.rb;
  };

  addHostToKerberosRealm = helpers.lib.writeRubyApplication {
    name = "add-host-to-kerberos-realm";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/add-host-to-kerberos-realm.rb;
  };

  extractKerberosHostKeytab = helpers.lib.writeRubyApplication {
    name = "extract-kerberos-host-keytab";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/extract-kerberos-host-keytab.rb;
  };

  extractKerberosKeytab = helpers.lib.writeRubyApplication {
    name = "extract-kerberos-keytab";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/extract-kerberos-keytab.rb;
  };

  kdcConvertDatabase = helpers.lib.writeRubyApplication {
    name = "kdc-convert-database";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/kdc-convert-database.rb;
  };

  kdcAddPrincipal = helpers.lib.writeRubyApplication {
    name = "kdc-add-principal";
    inherit pkgs;
    runtimeInputs = [ heimdal ];
    text = readFile ./static/kdc-add-principal.rb;
  };

  nsdRotateKeys = helpers.lib.writeRubyApplication {
    name = "nsd-rotate-keys";
    inherit pkgs;
    runtimeInputs = with pkgs; [ ldns.examples ];
    libInputs = [ ./static ];
    text = readFile ./static/nsd-rotate-keys.rb;
  };

  nsdSignZone = helpers.lib.writeRubyApplication {
    name = "nsd-sign-zone";
    inherit pkgs;
    runtimeInputs = with pkgs; [ ldns.examples coreutils ];
    libInputs = [ ./static ];
    text = readFile ./static/nsd-sign-zone.rb;
  };

  inherit (inputs.google-photo-uploader-flake.packages."${pkgs.stdenv.hostPlatform.system}")
    google-photo-uploader;

  oh-my-pi = callPackage ./pkgs/oh-my-pi.nix { src = inputs.oh-my-pi; };

  inherit (unstable) immich-cli immich-go;
}
