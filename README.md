<h1><samp>ls(1), written in <a href="https://github.com/anomalyco/blood">Blood</a>.</samp></h1>

lsb is the [fifteenth](https://xkcd.com/927/) ls(1) replacement.

<p align="center">
  <img src=".github/assets/screenshot.webp" alt="A long listing, columns and a tree in the snqn dark theme" />
</p>

### Usage

```sh
nix run . -- -la                        # list the working directory
nix run .#tree -- docs .github          # show both directory trees
nix run . -- --tree=1                   # show children and grandchildren
nix run . -- / --tree=3                 # count entries in large directories on a terminal
nix build                               # static executable and manual page in result
```

`tree` is a separate package. It works like `lsb --tree`. Use `-a` to show
hidden entries. The tree shows symbolic links inside a directory but does not
follow them.

On a terminal, if a directory has more than 32 visible entries, the tree shows a
count like `└─ … 194837 entries` instead of their names. Use `--no-summarize` to
see them all. Pipes and files get the full tree unless you pass `--summarize`.

On a terminal, the tree shows `!  Permission denied` below an entry it cannot access.
The `!` replaces the branch. File names always have a branch.
If you pipe or redirect the tree, the full error goes to standard error instead.
Either way, the listing continues and exits with status 1.

With `TERM=dumb` or a non-UTF-8 locale, the tree uses ASCII guides and lsb
omits icons. On a UTF-8 Linux console, the tree keeps its Unicode guides but
omits icons. If your font lacks the icons, use `--icons=never`.

The manual page `lsb(1)` describes the options. The flake supports
`aarch64-linux` and `x86_64-linux`.

### Speed

<p align="center">
  <img src=".github/assets/speed.svg" alt="Median times of nine ls programs for 10 entries and for /nix/store. See the table below." />
</p>

lsb had the lowest median in every row but one: with 10 entries and `-al`,
OpenBSD was 6% faster. In a separate test with 10 entries and 12,024 runs per
program, the medians were 95 µs for lsb, 106 µs for sbase and 108 µs for OpenBSD.

Median times in **milliseconds**:

|  Entries | Flags | **lsb** |   lsr | OpenBSD | sbase | busybox |   GNU | uutils |   eza |   lsd |
| -------: | :---- | ------: | ----: | ------: | ----: | ------: | ----: | -----: | ----: | ----: |
|       10 |       |   0.094 | 0.171 |   0.106 | 0.105 |   0.130 | 0.400 |  0.812 |  1.10 |  1.19 |
|       10 | `-al` |   0.168 | 0.205 |   0.158 | 0.197 |   0.256 |  1.08 |   2.55 |  1.68 |  2.38 |
|      100 |       |   0.118 | 0.315 |   0.153 | 0.164 |   0.217 | 0.450 |  0.924 |  1.27 |  1.52 |
|      100 | `-al` |   0.205 | 0.340 |   0.309 |  1.18 |   0.334 |  1.24 |   2.63 |  2.16 |  3.09 |
|    1,000 |       |   0.496 |  2.30 |   0.801 |  1.85 |    1.78 |  1.74 |   3.84 |  4.83 |  7.79 |
|    1,000 | `-al` |    1.40 |  2.77 |    3.32 |  13.3 |    3.78 |  3.87 |   7.64 |  18.5 |  11.8 |
|   10,000 |       |    3.12 |  24.5 |    8.44 |  12.2 |    19.3 |  15.3 |   23.4 |  24.5 |  45.4 |
|   10,000 | `-al` |    6.06 |  26.4 |    29.0 |  78.8 |    29.7 |  26.7 |   56.4 |  49.0 |  65.8 |
| ≈199,000 |       |     110 |   468 |     382 |   290 |     551 |   346 |    496 |   764 |  1243 |
| ≈199,000 | `-al` |     138 |   473 |     744 |  1168 |     697 |   692 |   1058 |   906 |  1484 |

`hyperfine -N` measured each command from launch to exit with warm caches
and output to `/dev/null` (ARM64, Linux 7.3.9). The first four directories
contain empty files named `file1` through `fileN`. The last is `/nix/store`,
which grew by 361 entries while it was measured. The tests with 10 and 100
entries used CPU 12. The others could use all 18 CPUs.

Each command ran in 18 blocks. Some programs slow down the next one, thus each
program ran right after every other program twice. The table includes all timed
runs: 1,350, 918, 198, 90 and 18 per command, respectively. The programs format
and sort the output differently.

| Program                                                      | Version                                                           | Executable                                                                     |
| :----------------------------------------------------------- | :---------------------------------------------------------------- | :----------------------------------------------------------------------------- |
| lsb                                                          | 0.1.0                                                             | static                                                                         |
| [lsr](https://tangled.org/rockorager.dev/lsr)                | 1.0.0                                                             | static                                                                         |
| [OpenBSD](https://github.com/openbsd/src/tree/master/bin/ls) | source of 25 December 2026                                        | static, built for Linux with `fts`, `qsort` and the user name cache of OpenBSD |
| [sbase](https://core.suckless.org/sbase/)                    | `52f075d` ([ubase](https://core.suckless.org/ubase/) has no `ls`) | static                                                                         |
| [busybox](https://busybox.net)                               | 1.37.0                                                            | static                                                                         |
| [GNU](https://www.gnu.org/software/coreutils/)               | coreutils 9.12                                                    | dynamic                                                                        |
| [uutils](https://github.com/uutils/coreutils)                | coreutils 0.13.0 (Rust)                                           | dynamic                                                                        |
| [eza](https://github.com/eza-community/eza)                  | 0.23.5                                                            | dynamic                                                                        |
| [lsd](https://github.com/lsd-rs/lsd)                         | 1.2.0                                                             | dynamic                                                                        |

A dynamic executable needs more time to start. The effect is large with 10 and
100 entries.

### Development

```sh
nix develop                  # shell with Blood 0.0.23, clang, musl and scdoc
blood test
blood check && blood lint
blood run lsb.main -- -la
blood run lsb.tree.main -- docs .github
```

The flake starts the compiler with bubblewrap, thus the system must permit
unprivileged user namespaces.

On ARM64, `startup.ld` puts the code for a short listing on the same 64 KiB of the
executable. If you rename a function on that path, change its name in `startup.ld`
too. The linker does not warn about a name that matches nothing.

### Thanks to

- [rockorager](https://github.com/rockorager), who wrote
  [lsr](https://tangled.org/rockorager.dev/lsr). The options, the output format,
  the icons and the colors of lsb come from it.
- [sourcefrog/natsort](https://github.com/sourcefrog/natsort) for the natural
  order
