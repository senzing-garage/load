# Coverage

Configuration files for [go-test-coverage], one per operating system.
The three files must stay byte-identical.

Run the same check locally with `make clean setup check-coverage`,
which uses the file for your operating system.

## testcoverage.yaml

- [testcoverage.yaml]
- Used by `coverage:` in [go-test-linux.yaml]

## testcoverage-darwin.yaml

- [testcoverage-darwin.yaml]
- Used by `coverage:` in [go-test-darwin.yaml]

## testcoverage-windows.yaml

- [testcoverage-windows.yaml]
- Used by `coverage:` in [go-test-windows.yaml]

## References

- [go-test-coverage]
  - [go-test-coverage configuration]
  - [go-test-coverage badge]

[go-test-darwin.yaml]: ../workflows/README.md#go-test-darwinyaml
[go-test-linux.yaml]: ../workflows/README.md#go-test-linuxyaml
[go-test-windows.yaml]: ../workflows/README.md#go-test-windowsyaml
[testcoverage.yaml]: testcoverage.yaml
[testcoverage-darwin.yaml]: testcoverage-darwin.yaml
[testcoverage-windows.yaml]: testcoverage-windows.yaml
[go-test-coverage]: https://github.com/vladopajic/go-test-coverage
[go-test-coverage configuration]: https://github.com/vladopajic/go-test-coverage?tab=readme-ov-file#config
[go-test-coverage badge]: https://github.com/vladopajic/go-test-coverage/blob/main/docs/badge.md
