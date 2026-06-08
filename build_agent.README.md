Always run all tests with a set timeout because swipl server will not stop by itself.
` timeout 10 swipl -g "consult(load),load_tests,run_tests" -t halt 2>&1 | tail -20`