.PHONY: help install test clean

help:
	@echo "Available commands:"
	@echo "  make install - Install the system"
	@echo "  make test    - Run tests"
	@echo "  make clean   - Clean up"

install:
	@echo "Installing..."
	@docker-compose up -d

test:
	@echo "Running tests..."
	@./scripts/run-tests.sh

clean:
	@echo "Cleaning..."
	@docker-compose down
