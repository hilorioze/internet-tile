{pkgs, ...}: {
  env = let
    buildToolsVersion = "36.0.0"; # the default of android gradle plugin 9.5

    androidHome = "${(pkgs.androidenv.composeAndroidPackages {
      platformVersions = ["37.0"];
      buildToolsVersions = [buildToolsVersion];
    }).androidsdk}/libexec/android-sdk";
  in {
    ANDROID_HOME = androidHome;
    ANDROID_SDK_ROOT = androidHome; # github runners export their own sdk here, and gradle refuses two different sdk paths

    GRADLE_OPTS = toString [
      # the `aapt2` android gradle plugin fetches from maven looks for its loader at an fhs path; use the patched one from the sdk
      "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidHome}/build-tools/${buildToolsVersion}/aapt2"

      # the plugin warns on every build that the override is experimental; silence it
      "-Dorg.gradle.project.android.sync.suppressAgpWarnings=UNSUPPORTED_PROJECT_OPTION_USE"
    ];
  };

  languages = {
    java.enable = true;

    nix = {
      enable = true;

      lsp.package = pkgs.nil;
    };
  };

  treefmt = {
    enable = true;

    config.programs = {
      # keep-sorted start block=yes newline_separated=yes
      alejandra = {
        enable = true;

        priority = 100;
      };

      deadnix.enable = true;

      keep-sorted.enable = true;

      statix.enable = true;
      # keep-sorted end
    };
  };

  git-hooks.hooks = let
    ignoredShellcheckRules = [
      # keep-sorted start
      "SC2086" # unquoted variables; referenced are safe
      "SC2162" # `read` without `-r`; intentional too, paths and stuff don't have backslashes
      # keep-sorted end
    ];
  in {
    # keep-sorted start block=yes newline_separated=yes
    actionlint = {
      enable = true;

      args = map (code: "-ignore=${code}") ignoredShellcheckRules;
    };

    check-merge-conflicts = {
      enable = true;

      fail_fast = true; # abort immediately so treefmt never runs on conflicted files
    };

    # use `.editorconfig` as the single source of truth for generic file normalization
    eclint = {
      enable = true;

      types = ["text"];

      # `eclint` only processes the first positional path, so let it discover tracked files itself
      pass_filenames = false;

      settings.fix = true;
    };

    treefmt = {
      enable = true;

      after = ["check-merge-conflicts"];
    };
    # keep-sorted end
  };

  devcontainer = {
    enable = true;

    settings = {
      # cache `/nix` between rebuilds
      mounts = ["source=devcontainer-nix,target=/nix,type=volume"];

      onCreateCommand = ''sudo sh -c 'printf "accept-flake-config = true\n" >> /etc/nix/nix.conf' '';

      customizations.vscode.extensions = [
        # keep-sorted start
        "EditorConfig.EditorConfig"
        "jnoortheen.nix-ide"
        "mkhl.direnv"
        "redhat.java"
        "vscjava.vscode-gradle"
        # keep-sorted end
      ];
    };
  };
}
