# cuisenv

[![CI](https://github.com/Cuis-Smalltalk/cuisenv/actions/workflows/ci.yml/badge.svg)](https://github.com/Cuis-Smalltalk/cuisenv/actions/workflows/ci.yml)

Manage your app's [Cuis](https://cuis.st) environment.

```sh
brew install cuis-smalltalk/tap/cuisenv
```

It also installs `cuis`, which opens Cuis. The first time, it downloads it:

```sh
cuis
```

## Projects

In the folder of the project:

```sh
cuisenv init                  # the latest Cuis
cuisenv init BaseForCuis7.10  # a commit, tag or branch of Cuis-Smalltalk-Dev
```

It downloads Cuis to `.cuis/base` and writes its commit in `.cuis-version`. Commit `.cuis-version`: whoever clones the project gets the same Cuis by running `cuis`.

To change the version, run `cuisenv init` with another one. It replaces `.cuis/base` and discards any change there.

`cuisenv version` shows the version of Cuis used in a folder.

## Packages

`cuisenv clone` downloads the repository of a package to `.cuis`, where `Feature require:` finds it:

```sh
cuisenv clone OSProcess                          # github.com/Cuis-Smalltalk/OSProcess
cuisenv clone user/OSProcess                     # github.com/user/OSProcess
cuisenv clone https://example.com/OSProcess.git
```

Whoever clones the project has to download its packages too.

## Without a project

Outside a project, `cuis` opens the Cuis in `~/.cuis/dev`. To update it to the latest one:

```sh
cuisenv update
```

Do not keep your work in `~/.cuis/dev`: updating discards any change there.

## Contributing

1. Fork and clone this repository.
2. In your clone, run `export PATH="$PWD/bin:$PATH"`. That terminal now uses your `cuisenv`, not the installed one.
3. Change `bin/cuisenv` and try it.
4. Run the tests with `bats test`. To install Bats: `brew install bash bats-core`.
5. Open a pull request. The tests run there too.
