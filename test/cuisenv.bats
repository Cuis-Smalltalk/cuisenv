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

commit_of() {
  git -C "$1" rev-parse HEAD
}

@test "without a command shows its commands" {
  # `cuisenv` is run without a command.
  # It fails and lists `init`, `use`, `clone`, `version` and `exec`.
  run cuisenv

  [[ $status -eq 1 ]]
  [[ $output == *"cuisenv init"*"cuisenv use"*"cuisenv clone"*"cuisenv version"*"cuisenv exec"* ]]
}

@test "on Windows, runs from PowerShell" {
  # `cuisenv` is run from PowerShell without a command.
  # It lists its commands and PowerShell receives that it failed.
  [[ $(uname) == MINGW64_NT-* ]] || skip

  run pwsh -Command 'cuisenv; exit $LASTEXITCODE'

  [[ $status -eq 1 ]]
  [[ $output == *"cuisenv init"* ]]
}

@test "'--version' shows the version of 'cuisenv'" {
  run cuisenv --version

  [[ $status -eq 0 ]]
  [[ $output =~ ^cuisenv\ [0-9]+\.[0-9]+\.[0-9]+$ ]]
}

@test "'use' without a version gives a folder without Cuis the latest one" {
  # A folder has no .cuis-version. `use` is run there without a version.
  # The folder has the latest Cuis, without its history, and .cuis-version has its commit.
  cuisenv use

  [[ $(cat .cuis-version) == "$LATEST" ]]
  [[ $(commit_of .cuis/base) == "$LATEST" ]]
  [[ $(git -C .cuis/base rev-parse --is-shallow-repository) == true ]]
}

@test "'use' without a version keeps the one the project already has" {
  # A project uses Cuis 7.7. `use` is run there without a version.
  # .cuis-version still has the commit of Cuis 7.7.
  enter_project_with_cuis_7_7

  cuisenv use

  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
}

@test "'use' with a commit gives a folder without Cuis that version" {
  # A folder has no .cuis-version. `use` is run there with the commit of Cuis 7.7.
  # The folder has Cuis 7.7, and .cuis-version has that commit.
  cuisenv use "$CUIS_7_7"

  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
  [[ $(commit_of .cuis/base) == "$CUIS_7_7" ]]
}

@test "'use' with a tag writes its commit" {
  # A folder has no .cuis-version. `use` is run there with BaseForCuis7.8, the tag of a commit of Cuis 7.7.
  # .cuis-version has that commit, not the tag.
  cuisenv use BaseForCuis7.8

  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
}

@test "'use' with a branch changes the version of the project" {
  # A project uses Cuis 7.7. `use` is run there with master, the branch of the latest Cuis.
  # The project has the latest Cuis, and .cuis-version has its commit.
  enter_project_with_cuis_7_7

  cuisenv use master

  [[ $(cat .cuis-version) == "$LATEST" ]]
  [[ $(commit_of .cuis/base) == "$LATEST" ]]
}

@test "'use' with a version that does not exist leaves a project as it was" {
  # A project uses Cuis 7.7 and has the package MyPackage in .cuis. `use` is run there with no-such-ref.
  # It fails with "Cuis no-such-ref does not exist".
  # The project still has Cuis 7.7 and MyPackage, and .cuis-version still has the commit of Cuis 7.7.
  enter_project_with_cuis_7_7
  mkdir .cuis/MyPackage

  run cuisenv use no-such-ref

  [[ $status -ne 0 ]]
  [[ $output == *"Cuis no-such-ref does not exist" ]]
  [[ $(commit_of .cuis/base) == "$CUIS_7_7" ]]
  [[ -d .cuis/MyPackage ]]
  [[ $(cat .cuis-version) == "$CUIS_7_7" ]]
}

@test "'use' in a subfolder of a project changes the version of that subfolder only" {
  # A project uses Cuis 7.7 and has the folder src. `use` is run in src with master, the branch of the latest Cuis.
  # src has the latest Cuis, and its .cuis-version has its commit.
  # The project still has Cuis 7.7, and its .cuis-version still has that commit.
  enter_project_with_cuis_7_7
  mkdir src
  cd src

  cuisenv use master

  [[ $(commit_of .cuis/base) == "$LATEST" ]]
  [[ $(cat .cuis-version) == "$LATEST" ]]
  [[ $(commit_of ../.cuis/base) == "$CUIS_7_7" ]]
  [[ $(cat ../.cuis-version) == "$CUIS_7_7" ]]
}

@test "'init' without a version creates the folder of a project with the latest Cuis" {
  # There is no folder app. `init` is run with app and without a version.
  # The folder app has the latest Cuis, and its .cuis-version has its commit.
  # The folder where `init` was run has no .cuis-version.
  cuisenv init app

  [[ $(commit_of app/.cuis/base) == "$LATEST" ]]
  [[ $(cat app/.cuis-version) == "$LATEST" ]]
  [[ ! -e .cuis-version ]]
}

@test "'init' with a version creates the folder of a project with that Cuis" {
  # There is no folder app. `init` is run with app and the commit of Cuis 7.7.
  # The folder app has Cuis 7.7, and its .cuis-version has that commit.
  cuisenv init app "$CUIS_7_7"

  [[ $(commit_of app/.cuis/base) == "$CUIS_7_7" ]]
  [[ $(cat app/.cuis-version) == "$CUIS_7_7" ]]
}

@test "'init' creates the folder of a project and the missing folders that contain it" {
  # There is no folder work. `init` is run with work/app and the commit of Cuis 7.7.
  # The folder work/app has Cuis 7.7, and its .cuis-version has that commit.
  cuisenv init work/app "$CUIS_7_7"

  [[ $(commit_of work/app/.cuis/base) == "$CUIS_7_7" ]]
  [[ $(cat work/app/.cuis-version) == "$CUIS_7_7" ]]
}

@test "'init' does not touch a folder that already exists" {
  # The folder app has a README.md. `init` is run with app.
  # It fails with "app already exists: to give it Cuis, run cuisenv use there".
  # The folder app has only its README.md.
  mkdir app
  touch app/README.md

  run cuisenv init app

  [[ $status -eq 1 ]]
  [[ $output == "app already exists: to give it Cuis, run cuisenv use there" ]]
  [[ $(ls -A app) == README.md ]]
}

@test "'init' without a folder shows the commands" {
  # `init` is run without a folder, in a folder without .cuis-version.
  # It fails and lists `init`, `use`, `clone`, `version` and `exec`.
  # There is still no .cuis-version there.
  run cuisenv init

  [[ $status -eq 1 ]]
  [[ $output == *"cuisenv init"*"cuisenv use"*"cuisenv clone"*"cuisenv version"*"cuisenv exec"* ]]
  [[ ! -e .cuis-version ]]
}

@test "'version' shows the version of the project from any of its folders" {
  enter_project_with_cuis_7_7
  mkdir src
  cd src

  run cuisenv version

  [[ $output == Cuis7.7-7976 ]]
}

@test "'version' ignores the images saved by the user" {
  enter_project_with_cuis_7_7
  touch .cuis/base/CuisImage/Cuis7.7-7976-app.image

  run cuisenv version

  [[ $output == Cuis7.7-7976 ]]
}

@test "'exec' fails outside a project" {
  # There is no .cuis-version. A script that prints the version of Cuis is run with `exec`.
  # It fails with "There is no project here: run cuisenv init my-app, or cuisenv use in a folder that already exists".
  run cuisenv exec -s "$BATS_TEST_DIRNAME/PrintVersion.st"

  [[ $status -eq 1 ]]
  [[ $output == "There is no project here: run cuisenv init my-app, or cuisenv use in a folder that already exists" ]]
}

@test "'exec' opens the version of the project" {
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

@test "Cuis loads a package of the project" {
  # A project uses Cuis 7.7 and has the package MyPackage.
  # `exec` is run with the option to require MyPackage, and Cuis loads it.
  enter_project_with_cuis_7_7
  echo "!provides: 'MyPackage' 1 0!" > MyPackage.pck.st

  run cuisenv exec -r MyPackage -d "StdIOWriteStream stdout nextPutAll: 'MyPackage loaded'. Smalltalk quit"

  [[ $output == *"MyPackage loaded"* ]]
}

@test "Cuis loads a package of a project that was moved after opening it" {
  # A project uses Cuis 7.7 and has the package MyPackage. Cuis was opened there, and then the project was moved.
  # `exec` is run in its new folder with the option to require MyPackage, and Cuis loads it.
  enter_project_with_cuis_7_7
  echo "!provides: 'MyPackage' 1 0!" > MyPackage.pck.st
  cuisenv exec -s "$BATS_TEST_DIRNAME/PrintVersion.st"
  cd ..
  mv project moved
  cd moved

  run cuisenv exec -r MyPackage -d "StdIOWriteStream stdout nextPutAll: 'MyPackage loaded'. Smalltalk quit"

  [[ $output == *"MyPackage loaded"* ]]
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

@test "'clone' downloads a package of Cuis-Smalltalk, and Cuis loads it" {
  # `use` gives a project the latest Cuis. In its folder src, `clone` is run with OSProcess.
  # The project has OSProcess in .cuis, and Cuis loads it.
  cuisenv use
  mkdir src
  cd src

  cuisenv clone OSProcess
  run cuisenv exec -s "$BATS_TEST_DIRNAME/LoadPackage.st"

  [[ -d ../.cuis/OSProcess ]]
  [[ $output == *"OSProcess loaded"* ]]
}

@test "'clone' downloads a package of another user" {
  enter_project_with_cuis_7_7

  cuisenv clone dtlewis290/Cuis-Smalltalk-OSProcess

  [[ $(git -C .cuis/Cuis-Smalltalk-OSProcess remote get-url origin) == https://github.com/dtlewis290/Cuis-Smalltalk-OSProcess ]]
}

@test "'clone' downloads a package from any address" {
  enter_project_with_cuis_7_7

  cuisenv clone https://github.com/Cuis-Smalltalk/Measures.git

  [[ $(git -C .cuis/Measures remote get-url origin) == https://github.com/Cuis-Smalltalk/Measures.git ]]
}

@test "'clone' does not touch a package that is already there" {
  enter_project_with_cuis_7_7
  mkdir .cuis/OSProcess
  echo mine > .cuis/OSProcess/README.md

  run cuisenv clone OSProcess

  [[ $status -eq 1 ]]
  [[ $output == *"already exists"* ]]
  [[ $(cat .cuis/OSProcess/README.md) == mine ]]
}

@test "'clone' fails if the repository does not exist" {
  enter_project_with_cuis_7_7

  run cuisenv clone NoSuchPackage

  [[ $status -eq 1 ]]
  [[ $output == *"It does not exist or is private"*"Could not clone https://github.com/Cuis-Smalltalk/NoSuchPackage" ]]
  [[ $output != *fatal* ]]
}

@test "'clone' fails outside a project" {
  # There is no .cuis-version. `clone` is run with OSProcess.
  # It fails with "There is no project here: run cuisenv init my-app, or cuisenv use in a folder that already exists".
  run cuisenv clone OSProcess

  [[ $status -eq 1 ]]
  [[ $output == "There is no project here: run cuisenv init my-app, or cuisenv use in a folder that already exists" ]]
}
