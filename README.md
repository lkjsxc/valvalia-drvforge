# Drv Forge experiment

This experiment uses valvalia to write Nix build files (`.drv`) on
x86-64 Linux. It is not part of [ValvaliaOS](https://github.com/lkjsxc/valvaliaos).

The [original experiment](https://github.com/lkjsxc/valvaliaos/commit/3254dfafd61fbf5fa135e60971c3189b9494a16d)
builds a two-line generation manifest. The first line names a shell wrapper
in the Nix store. The second names a service script to run with that wrapper.
The test keeps the original greeting, `hello from ValvaliaOS`, so the files
and their store paths stay unchanged.

[The valvalia description](generation.vva) passes typed output handles
to the generation. Drv Forge records the dependencies when it inserts
their paths. Changing the service selection from `out` to the undeclared
`dev` fails checking before Nix runs.

## Run the test

Use x86-64 Linux, Python 3.10 or later, Git and Docker with Linux
containers. [The input pins](inputs.json) identify the valvalia compiler,
the Drv Forge source files in the valvalia repository and the Nix image.
If you already have the pinned compiler, set `VALVALIA_COMPILER` to its
executable. Otherwise, build it from the stored seed in a fresh directory
with Git, Bash, gzip and the usual Linux command line tools.

```sh
git init target/valvalia
revision=$(python3 -c 'import json; print(json.load(open("inputs.json"))["compiler_commit"])')
git -C target/valvalia fetch --depth=1 https://github.com/lkjsxc/valvalia.git "$revision"
git -C target/valvalia checkout --detach FETCH_HEAD
sh target/valvalia/tools/bootstrap.sh
export VALVALIA_COMPILER="$PWD/target/valvalia/target/valvalia"
```

From this checkout, run

```sh
./check
```

The check verifies the compiler and module hashes. It downloads three
files from the pinned valvalia commit. To use a local Git repository
that contains that commit, set `VALVALIA_REPO` to its directory. Docker
pulls the pinned image if needed.

The check first tests the valid description and the missing output.
It then asks Nix to instantiate [the equivalent expression](generation.nix).
Both the interpreter and the native executable receive only an empty
output directory. For each engine the check compares all three store
filenames and every byte of the derivation files with Nix's files.
It registers the generated files in a fresh store, realises the generation,
checks both paths in the manifest and runs the service. The final line
should report `2/2 engines, complete`.

## Scope

The test uses disposable Linux containers with networking
disabled and no host mounts. Nix sandboxing is off inside them. The shell
and chmod come from the image. The test trusts the builder scripts and
uses direct store registration only for these fixtures.

This demonstrates package selection, dependency tracking and a runnable
manifest. It does not boot a system, install anything into the host store,
supervise services or enforce permissions inside shell scripts.
