# Clean Repository

This is a clean repository that follows all dependency minimization principles.

## Usage

Install the system:
```bash
make install
```

Run tests:
```bash
make test
```

Clean up:
```bash
make clean
```

## Architecture

All operations use Make commands. No direct tool invocations.
All external tools run in Docker containers.
