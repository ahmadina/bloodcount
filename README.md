<div align="center">

<img src="assets/logo.svg" alt="A drop of blood with five tally marks" width="96">

# bloodcount

[![BloodPkg](https://bloodpkg.org/badge/ahmadina/bloodcount.svg)](https://bloodpkg.org/pkg/ahmadina/bloodcount/)

**A blood test for your codebase. The Count will see you now.**

[Get started](#get-started) · [The panel](#the-panel) · [Transfusions](#transfusions) · [Badge](#badge) · [CI](#strict) · [Options](#options) · [Contributing](CONTRIBUTING.md)

<img src="assets/left-pad.svg" alt="The report for left-pad: no pulse and mild anemia. The Count would rather have the garlic." width="750">

<sub><a href="https://github.com/left-pad/left-pad">left-pad</a>. A flatline is what it looks like.</sub>

</div>

> [!WARNING]
> **bloodcount is not a medical device.** It is also written in [Blood](https://github.com/anomalyco/blood), which is early pre-alpha and changes often. It is pinned to Blood 0.0.26.

bloodcount takes a sample from a Git repository, runs five tests on it and prints the results the way `blood` prints its own.

- **Five readings, to scale.** The tick in the middle of each bar is the edge of normal.
- **Findings, not just numbers.** Each problem gets a card with the evidence and a prescription. The Count has several for each, and a repository always gets the same one.
- **A year of pulse.** One bar for every week, so a dead project looks dead.
- **Pictures.** `--svg` draws the report for a README. The one above was made that way.
- **Harmless.** It writes no files, and [`package.blood`](package.blood) never asks for the network, so the compiler refuses code that tries to use it.

## Get started

You need `git`. Download the archive for your system from the [latest release](../../releases/latest):

| System | Archive |
|---|---|
| macOS 15 or newer, Apple silicon | `bloodcount-<version>-macos-arm64.tar.gz` |
| Linux, x86-64 | `bloodcount-<version>-linux-x86_64.tar.gz` |
| Linux, ARM64 | `bloodcount-<version>-linux-arm64.tar.gz` |

```sh
tar -xzf bloodcount-*.tar.gz
cd bloodcount-*/
./bloodcount ~/code/that-old-project
```

On Linux it needs glibc 2.36 or newer, as in Ubuntu 24.04 and Debian 12. The program is not notarized by Apple, so macOS blocks it when a browser downloaded it. To allow it, run `xattr -d com.apple.quarantine bloodcount`.

### From source

You need [Blood](https://blood-lang.org), Clang 16 or newer, and `git`.

```sh
git clone https://github.com/ahmadina/bloodcount
cd bloodcount
blood build bloodcount.main --release -o bloodcount

./bloodcount ~/code/that-old-project
```

Put `bloodcount` on your `PATH` to examine whichever repository you are in.

## The panel

| Reading | Measures | Abnormal | Critical |
|---|---|---|---|
| **pulse** | commits a week, over the last 12 weeks | under 1.0 | under 0.1 |
| **iron** | test files among source files | under 20% | under 5% |
| **cholesterol** | size of `node_modules`, `vendor`, `target`, `venv`, `.venv` and `Pods` | 500 MiB | 1000 MiB |
| **cortisol** | commits between midnight and 5 am on the author's clock, over the last 52 weeks | 10% | 25% |
| **glucose** | lines with `TODO`, `FIXME`, `HACK` or `XXX`, per 1000 lines | 2.0 | 5.0 |

Results are marked the way labs mark them: `H` is high, `L` is low, and `HH` or `LL` is critical.

The **blood type** is the language with the most code. `JavaScript+` has test files and `JavaScript-` has none.

### Transfusions

`--match` puts two repositories side by side and checks whether either could take the other's code.

```sh
./bloodcount --match redis react
```

<img src="assets/match.svg" alt="Redis and React side by side. Redis, C+, can give to React, JavaScript+. React cannot give to Redis. One gives, one takes. The Count relates." width="750">

- **Language comes first.** The same language is a match, and so are close relatives: JavaScript, TypeScript, Vue and Svelte; Java, Kotlin and Scala; C and C++.
- **Then tests.** `Go-` can give to `Go+`, but `Go+` cannot give to `Go-`: the recipient has never seen a test and would reject it.
- **C is the universal donor.** Everything links to it. Tests still count, so only `C-` can give to everyone.

### Badge

`--badge` prints the blood type as a small SVG, in the color of the worst reading: green when all is normal, amber for abnormal and red for critical.

```sh
./bloodcount --badge react > blood.svg
```

| [React](https://github.com/facebook/react) | [Express](https://github.com/expressjs/express) | [nginx](https://github.com/nginx/nginx) |
|:---:|:---:|:---:|
| <img src="assets/badge-react.svg" alt="blood type: JavaScript+, in green"> | <img src="assets/badge-express.svg" alt="blood type: JavaScript+, in amber"> | <img src="assets/badge-nginx.svg" alt="blood type: C-, in red"> |

### Strict

`--strict` exits with 1 when a reading is critical, so that CI can turn a build down. Abnormal readings pass.

```sh
./bloodcount --strict nginx
```

<img src="assets/strict.svg" alt="The report for nginx: 0 of 412 source files are tests. Strict failed on iron, exit 1." width="750">

nginx is in better health than it looks: its tests live in [a repository of their own](https://github.com/nginx/nginx-tests), and the Count only examines the one on the table.

CI services often clone only the last commit, which would leave any project without a pulse. `--strict` refuses such a clone, so fetch all of it. With GitHub Actions:

```yaml
- uses: actions/checkout@v5
  with:
    fetch-depth: 0
```

<sub>The pictures of Redis, React, Express and nginx are from December 2026.</sub>

### Is this scientific?

No. The limits were chosen by feel, and a file counts as a test if its name looks like one. Source counts only include files that Git tracks, up to 1 MiB each. Cholesterol is different: it is the size on disk of dependency folders at the top of the repository or one folder down. A fresh clone usually shows 0 because nothing is installed yet.

## Options

| Option | What it does |
|---|---|
| `PATH` | the repository to examine (default: the one you are in) |
| `--match` | examines two repositories, `PATH PATH`, and checks whether they could share blood |
| `--json` | prints the report as JSON |
| `--svg` | prints the report as an SVG picture |
| `--badge` | prints the blood type as an SVG badge |
| `--strict` | exits with 1 when a reading is critical |

Color is on in a terminal. `NO_COLOR=1` turns it off, and `FORCE_COLOR=1` keeps it on in a pipe.

`--badge` and `--strict` do not go with `--match`.

bloodcount exits with 0 when there is a report, however bad, and with 2 when there is nothing to examine. Only `--strict` exits with 1.

## Contributing and license

New readings, better jokes and more languages are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). Report vulnerabilities as [SECURITY.md](SECURITY.md) describes.

bloodcount is a community project, not made or endorsed by the Blood team. [MIT](LICENSE).
