# cuisenv

[![CI](https://github.com/Cuis-Smalltalk/cuisenv/actions/workflows/ci.yml/badge.svg)](https://github.com/Cuis-Smalltalk/cuisenv/actions/workflows/ci.yml)

Manage your app's [Cuis](https://cuis.st) environment.

On macOS and Linux, with [Homebrew](https://brew.sh):

```sh
brew install cuis-smalltalk/tap/cuisenv
```

On Windows, with [Chocolatey](https://chocolatey.org):

```powershell
choco install cuisenv
```

To start a project and open its Cuis:

```sh
cuisenv init my-app
cd my-app
cuis
```

## Projects

To start a project:

```sh
cuisenv init my-app                  # the latest Cuis
cuisenv init my-app BaseForCuis7.10  # a commit, tag or branch of Cuis-Smalltalk-Dev
```

In the folder of a project that already exists:

```sh
cuisenv use
cuisenv use BaseForCuis7.10
```

Both download Cuis to `.cuis/base` and write its commit in `.cuis-version`. Commit `.cuis-version`: whoever clones the project gets the same Cuis by running `cuis`.

To change the version, run `cuisenv use` with another one. It discards any change in `.cuis/base`.

To discard those changes and keep the version, run `cuisenv reset`. It also deletes the images saved in `.cuis/base`, and keeps the packages.

`cuis` works from any folder of the project. Cuis creates `NewPackages`, `UserChanges` and its other folders next to `.cuis-version`.

`cuisenv version` shows the version of Cuis used in a folder.

## Packages

To download a package to `.cuis`, where `Feature require:` finds it:

```sh
cuisenv clone OSProcess                          # github.com/Cuis-Smalltalk/OSProcess
cuisenv clone user/OSProcess
cuisenv clone https://example.com/OSProcess.git
cuisenv clone user/OSProcess my-branch           # a commit, tag or branch of the package
```

If the package is already there, `cuisenv clone` replaces it and discards any change in it.

Whoever clones the project has to download its packages too.

## Options for the VM

`cuis` passes the options in `VMOPT` to the VM. To run a script without opening a window:

```sh
VMOPT="-headless" cuis -s RunTests.st
```

## Contributing

1. Fork and clone this repository.
2. In your clone, run `export PATH="$PWD/bin:$PATH"`.
3. Change `bin/cuisenv` and try it.
4. Run the tests with `bats test`. To install Bats: `brew install bash bats-core`.
5. Open a pull request.

Commits must follow [Conventional Commits](https://www.conventionalcommits.org) to make it easier to infer the next [semantic version](https://semver.org).
