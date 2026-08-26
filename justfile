# List available commands.
default:
    @just --list

# Install backend and frontend dependencies from their lockfiles.
install:
    uv sync --directory backend --locked
    pnpm --dir frontend install --frozen-lockfile

# Run the backend and frontend development servers together.
dev:
    #!/usr/bin/env bash
    set -euo pipefail
    trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
    uv run --directory backend uvicorn app.main:app --reload &
    pnpm --dir frontend dev &
    wait -n

# Run the backend development server.
backend:
    uv run --directory backend uvicorn app.main:app --reload

# Run the frontend development server.
frontend:
    pnpm --dir frontend dev

# Run all backend and frontend tests.
test: test-backend test-frontend

# Run backend tests.
test-backend:
    uv run --directory backend pytest

# Run frontend tests.
test-frontend:
    pnpm --dir frontend test

# Lint the frontend.
lint:
    pnpm --dir frontend lint

# Build the frontend for production.
build:
    pnpm --dir frontend build

# Run all tests, linting, and production builds.
check: test lint build
