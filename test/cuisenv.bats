load helper

setup_file() {
  use_temporary_home
  export REPOSITORY=https://github.com/Cuis-Smalltalk/Cuis-Smalltalk-Dev.git
  export LATEST=$(git ls-remote "$REPOSITORY" HEAD | cut -f 1)

  mkdir "$BATS_FILE_TMPDIR/project"
  cd "$BATS_FILE_TMPDIR/project"
  echo "$CUIS_7_7" > .cuis-version
  cuisenv version
}

# A copy saves downloading Cuis in each test.
enter_project_with_cuis_7_7() {
  cp -R "$BATS_FILE_TMPDIR/project" project
  cd project
}

replace_the_cuis_of_the_home_with_7_7() {
  cuisenv update
  git -C ~/.cuis/base fetch --depth 1 "$REPOSITORY" "$CUIS_7_7"
  git -C ~/.cuis/base checkout FETCH_HEAD
}

commit_of() {
  git -C "$1" rev-parse HEAD
}

@test "without a command shows its commands" {
  run cuisenv

  [[ $status -eq 1 ]]
  [[ $output == *"cuisenv init"*"cuisenv clone"*"cuisenv update"*"cuisenv version"*"cuisenv exec"* ]]
}

@test "--version shows the version of cuisenv" {
  run cuisenv --version

  [[ $status -eq 0 ]]
  [[ $output =~ ^cuisenv\ [0-9]+\.[0-9]+\.[0-9]+$ ]]
}

@test "init gives the project the latest Cuis" {
  cuisenv init

  [[ $(cat .cuis-version) == "$LATEST" ]]
  [[ $(commit_of .cuis/base) == "$LATEST" ]]
  [[ $(git -C .cuis/base rev-parse --is-shallow-repository) == true ]]
}

@test "init keeps the version of a project that already has one" {
  enter_project_with_cuis_7_7

  cuisenv init

  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
}

@test "init with a commit gives the project that Cuis" {
  cuisenv init "$CUIS_7_7"

  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
  [[ $(commit_of .cuis/base) == "$CUIS_7_7" ]]
}

@test "init with a tag writes its commit" {
  cuisenv init BaseForCuis7.8

  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
}

@test "init with a branch changes the version of the project" {
  enter_project_with_cuis_7_7

  cuisenv init master

  [[ $(cat .cuis-version) == "$LATEST" ]]
  [[ $(commit_of .cuis/base) == "$LATEST" ]]
}

@test "init with a ref that does not exist keeps the version of the project" {
  enter_project_with_cuis_7_7

  run cuisenv init no-such-ref

  [[ $status -ne 0 ]]
  [[ $output == *"Cuis no-such-ref does not exist" ]]
  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
}

@test "version shows the version of the project from any of its folders" {
  enter_project_with_cuis_7_7
  mkdir src
  cd src

  run cuisenv version

  [[ $output == Cuis7.7-7976 ]]
}

@test "version ignores the images saved by the user" {
  enter_project_with_cuis_7_7
  touch .cuis/base/CuisImage/Cuis7.7-7976-app.image

  run cuisenv version

  [[ $output == Cuis7.7-7976 ]]
}

@test "exec opens the latest Cuis outside a project" {
  run cuisenv exec -s "$BATS_TEST_DIRNAME/PrintVersion.st"

  [[ $output == *"Hello from Cuis"* ]]
  [[ $(commit_of ~/.cuis/base) == "$LATEST" ]]
}

@test "exec opens the version of the project" {
  enter_project_with_cuis_7_7

  run cuisenv exec -s "$BATS_TEST_DIRNAME/PrintVersion.st"

  [[ $output == *"Hello from Cuis7.7"* ]]
}

@test "in a folder of the project, Cuis creates its folders in the project" {
  enter_project_with_cuis_7_7
  mkdir src
  cd src
  cp "$BATS_TEST_DIRNAME/PrintVersion.st" .

  run cuisenv exec -s PrintVersion.st

  [[ $output == *"Hello from Cuis7.7"* ]]
  [[ -d ../UserChanges ]]
  [[ ! -e UserChanges ]]
}

@test "outside a project, Cuis creates its folders in the home" {
  run cuisenv exec -s "$BATS_TEST_DIRNAME/PrintVersion.st"

  [[ -d ~/UserChanges ]]
  [[ ! -e UserChanges ]]
}

@test "the .cuis-version of the home is used outside a project" {
  enter_project_with_cuis_7_7
  export HOME=$PWD
  cd ..

  run cuisenv version

  [[ $output == Cuis7.7-7976 ]]
}

@test "update replaces the Cuis of the home with the latest one" {
  replace_the_cuis_of_the_home_with_7_7
  echo change >> ~/.cuis/base/README.md
  touch ~/.cuis/base/CuisImage/Cuis-mine.image

  cuisenv update

  [[ $(commit_of ~/.cuis/base) == "$LATEST" ]]
  [[ -z $(git -C ~/.cuis/base status --porcelain --ignored) ]]
}

@test "update does not change a home with a .cuis-version" {
  enter_project_with_cuis_7_7
  export HOME=$PWD

  run cuisenv update

  [[ $status -eq 1 ]]
  [[ $output == "Your home uses 631c69c (.cuis-version): to change it, run cuisenv init <ref> there" ]]
  [[ $(commit_of ~/.cuis/base) == "$CUIS_7_7" ]]
}

@test "only update changes the Cuis of the home" {
  replace_the_cuis_of_the_home_with_7_7

  run cuisenv version

  [[ $output == Cuis7.7-7976 ]]
}

@test "update does not change the Cuis of a project" {
  enter_project_with_cuis_7_7
  echo change >> .cuis/base/README.md

  run cuisenv update

  [[ $output == *"This folder still uses 631c69c (.cuis-version)"* ]]
  [[ $(git -C .cuis/base status --porcelain) == " M README.md" ]]
}

@test "changing .cuis-version replaces Cuis and keeps the packages" {
  enter_project_with_cuis_7_7
  mkdir .cuis/MyPackage
  echo change >> .cuis/base/README.md
  touch .cuis/base/CuisImage/Cuis-mine.image
  echo "$LATEST" > .cuis-version

  cuisenv version

  [[ $(commit_of .cuis/base) == "$LATEST" ]]
  [[ -z $(git -C .cuis/base status --porcelain --ignored) ]]
  [[ -d .cuis/MyPackage ]]
}

@test "a failed download is tried again" {
  echo 1111111111111111111111111111111111111111 > .cuis-version
  run cuisenv version

  run cuisenv version

  [[ $status -ne 0 ]]
  [[ $output == *"Cuis 1111111111111111111111111111111111111111 does not exist" ]]
}

@test "a download shows only its progress" {
  echo "$CUIS_7_7" > .cuis-version

  run --separate-stderr cuisenv version

  [[ $output == Cuis7.7-7976 ]]
  [[ $stderr == "Downloading Cuis 631c69c..."*"100%" ]]
  [[ -z $(tr "\r" "\n" <<<"$stderr" | grep -v "^Downloading Cuis 631c69c...") ]]
}

@test "the repository of the project ignores .cuis" {
  enter_project_with_cuis_7_7
  git init

  [[ $(git status --porcelain) == "?? .cuis-version" ]]
}

@test "clone downloads a package of Cuis-Smalltalk, and Cuis loads it" {
  cuisenv init
  mkdir src
  cd src

  cuisenv clone OSProcess
  run cuisenv exec -s "$BATS_TEST_DIRNAME/LoadPackage.st"

  [[ -d ../.cuis/OSProcess ]]
  [[ $output == *"OSProcess loaded"* ]]
}

@test "clone downloads a package of another user" {
  enter_project_with_cuis_7_7

  cuisenv clone dtlewis290/Cuis-Smalltalk-OSProcess

  [[ $(git -C .cuis/Cuis-Smalltalk-OSProcess remote get-url origin) == https://github.com/dtlewis290/Cuis-Smalltalk-OSProcess ]]
}

@test "clone downloads a package from any address" {
  enter_project_with_cuis_7_7

  cuisenv clone https://github.com/Cuis-Smalltalk/Measures.git

  [[ $(git -C .cuis/Measures remote get-url origin) == https://github.com/Cuis-Smalltalk/Measures.git ]]
}

@test "clone does not touch a package that is already there" {
  enter_project_with_cuis_7_7
  mkdir .cuis/OSProcess
  echo mine > .cuis/OSProcess/README.md

  run cuisenv clone OSProcess

  [[ $status -eq 1 ]]
  [[ $output == *"already exists"* ]]
  [[ $(cat .cuis/OSProcess/README.md) == mine ]]
}

@test "clone fails if the repository does not exist" {
  enter_project_with_cuis_7_7

  run cuisenv clone NoSuchPackage

  [[ $status -eq 1 ]]
  [[ $output == *"It does not exist or is private"*"Could not clone https://github.com/Cuis-Smalltalk/NoSuchPackage" ]]
  [[ $output != *fatal* ]]
}

@test "clone fails outside a project" {
  run cuisenv clone OSProcess

  [[ $status -eq 1 ]]
  [[ $output == "There is no .cuis-version here: run cuisenv init first" ]]
}
