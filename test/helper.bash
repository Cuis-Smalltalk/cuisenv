bats_require_minimum_version 1.5.0

use_temporary_home() {
  export BATS_TEST_TIMEOUT=120
  export PATH=$BATS_TEST_DIRNAME/../bin:$PATH
  export HOME=$BATS_FILE_TMPDIR/home
  export CUIS_7_7=631c69cfe6f3708248198b14635b4d0e42fa1481

  mkdir "$HOME"
}

setup() {
  cd "$BATS_TEST_TMPDIR"
}
