# Test Smart Directory

This repository recreates the SmartDirectory imagined by BPCE in a Foundry-based environment to thoroughly test the protocol and improve its logic and security assurances.

## Project Structure

```
test-smart-directory/
├── .vscode/                     # Vscode IDE settings
├── assets/
├── lib/                         # External dependencies
├── mock/                        # Mocked contracts for test purposes
├── script/                      # Deployment script contracts
├── src/                         # SmartDirectory source code
│   └── v2/                      # SmartDirectory v2 proposal (work in progress)
├── test/
│   └── unit/                    # Unit tests
├── .gitignore
├── .gitmodule
├── foundry.lock
├── foundry.toml                 # Foundry config
├── Makefile
├── NOTES.md                     # SmartDirectory protocol notes
└── README.md
```

## Getting Started

Make sure to install **Foundry** before going any further.

```sh
curl -L https://foundry.paradigm.xyz | bash
foundryup
foundryup -v # this command should work
```

Optional: If you want to visualize tests coverage in the browser, you must install lcov.

```sh
brew install lcov
```

## Project commands

```sh
make install        # install all dependencies
make test           # run all tests
make coverage       # check test coverage
make view-coverage  # open a tab in a browser to visualize test coverage line by line
```

## SmartDirectory AdminCode Constraints

|                                    | parentsAuthorized | selfDeclaration |
| ---------------------------------- | ----------------- | --------------- |
| createReference (active)           | ✅                | ✅              |
| updateReferenceStatus (active)     | ✅                | ✅              |
| createRegistrant (parent, active)  | ✅                | ❌              |
| disableRegistrant (parent, active) | ✅                | ❌              |
| updateRegistrantUri (active)       | ✅                | ✅              |
| setActivationCode (parent)         | ✅                | ✅              |

## SmartDirectory ActivationCode Paths

- pending -> active -> closed
- pending -> closed
- Cannot reset to pending.
- Cannot change once closed.

## Coverage Progress

![Progress Coverage](assets/coverage-progress.png)
