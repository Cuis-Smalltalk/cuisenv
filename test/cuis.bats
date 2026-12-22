load helper

setup_file() {
  use_temporary_home
}

@test "without arguments downloads Cuis and opens it" {
  echo "$CUIS_7_7" > .cuis-version

  cuis >/dev/null 2>&1 3>&- &
  until ps -ww -o command= -p $! | grep -i "squeak .*Cuis7.7-7976.image"; do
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
