# Contributing

Bug reports, new readings and better jokes are welcome. For a new reading, open an issue first, so that we can agree on what it measures.

## Setup

You need Blood 0.0.26, Clang 16 or newer, and `git`.

```sh
blood check
blood lint
blood test
```

All three have to pass. CI runs them on every pull request.

## Where things are

| File | What it does |
|---|---|
| `src/main.blood` | the command line |
| `src/git.blood` | asks `git` for the history and the tracked files |
| `src/scan.blood` | counts lines, markers, languages and bytes |
| `src/panel.blood` | turns counts into readings and findings |
| `src/crossmatch.blood` | decides who can give blood to whom |
| `src/remarks.blood` | holds the prescriptions and verdicts, and picks one |
| `src/render.blood` | lays the report out as lines of colored text |
| `src/paint.blood` | turns those lines into escape codes or SVG |

`panel.blood`, `crossmatch.blood`, `remarks.blood`, `render.blood` and `paint.blood` need no access to anything, so their tests need no files. Keep it that way.

If you change how the report looks, make the pictures in the README again:

```sh
mkdir /tmp/patients
for each in left-pad/left-pad redis/redis facebook/react expressjs/express nginx/nginx; do
  git clone --single-branch --filter=blob:none "https://github.com/$each" "/tmp/patients/${each#*/}"
done

./bloodcount --svg /tmp/patients/left-pad > assets/left-pad.svg
./bloodcount --match --svg /tmp/patients/redis /tmp/patients/react > assets/match.svg
./bloodcount --strict --svg /tmp/patients/nginx > assets/strict.svg
for each in react express nginx; do
  ./bloodcount --badge "/tmp/patients/$each" > "assets/badge-$each.svg"
done
```

The readings change with the projects, so check that the text around the pictures still fits.

## Releasing

1. Set the same version in `package.blood` and in `VERSION` in `src/main.blood`.
2. In `CHANGELOG.md`, move what is under `Unreleased` to a heading with that version and the date, and update the links at the end.
3. Push a tag: `git tag v1.2.3 && git push origin v1.2.3`.

The `release` workflow then tests and packs bloodcount on each system, and makes a draft release with the archives and their checksums. Read it through and publish it by hand.

`scripts/package.sh` makes the archive for your own machine, in `dist/`.

## Style

Follow `blood guide style` and `blood guide naming`. Tests go in a `*_tests.blood` file beside the code, with a sentence for a title.

A good prescription is short, makes fun of the code and not of a person, and says what to do next. No jokes about real illness.
