load helper

setup_file() {
  use_temporary_home
}

command_of() {
  if [[ $(uname) == MINGW64_NT-* ]]; then
    # The ps of Git Bash does not accept -w or -o.
    tr '\0' ' ' < "/proc/$1/cmdline"
  else
    ps -ww -o command= -p "$1"
  fi
}

@test "without arguments downloads Cuis and opens it" {
  echo "$CUIS_7_7" > .cuis-version

  cuis >/dev/null 2>&1 3>&- &
  until command_of $! | grep -iE 'squeak(\.exe)?"? .*Cuis7.7-7976.image'; do
    sleep 1
  done
  sleep 3

  # Fails if Cuis is no longer open.
  kill $!
}

@test "passes its arguments to Cuis" {
  echo "$CUIS_7_7" > .cuis-version

  run cuis -s "$BATS_TEST_DIRNAME/PrintVersion.st"

  [[ $output == *"Hello from Cuis7.7"* ]]
}

@test "on Windows, runs from PowerShell" {
  [[ $(uname) == MINGW64_NT-* ]] || skip
  echo "$CUIS_7_7" > .cuis-version

  run pwsh -Command "cuis -s $BATS_TEST_DIRNAME/PrintVersion.st"

  [[ $output == *"Hello from Cuis7.7"* ]]
}

@test "passes the options in VMOPT to the VM" {
  # The project uses Cuis 7.7 and VMOPT is "-stackpages 100 -eden 8m".
  # A script that prints the version of Cuis and the options its VM received is run with the cuis command.
  # It prints Cuis 7.7 and, as separate options, -stackpages, 100, -eden and 8m.
  echo "$CUIS_7_7" > .cuis-version
  export VMOPT="-stackpages 100 -eden 8m"

  run cuis -s "$BATS_TEST_DIRNAME/PrintVMOptions.st"

  [[ $output == *"Hello from Cuis7.7"* ]]
  [[ $output == *"<-stackpages><100><-eden><8m>"* ]]
}
