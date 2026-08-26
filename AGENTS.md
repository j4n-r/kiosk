# Repository Guidelines

## Purpose

This repository is a personal test bed for learning and experimenting with Nix flakes, Nix-based deployment, and Nix CI.

## Nix Ownership

The user wants to write and configure all Nix-related code themselves.

- Do not create or modify Nix flakes, Nix expressions, deployment configuration, or Nix CI configuration.
- Do not add Nix-related abstractions, generated configuration, or tooling on the user's behalf.
- You may explain Nix concepts, review Nix code, diagnose errors, or suggest changes when asked, but leave the actual edits to the user.
- If an application change appears to require a Nix change, implement the application portion and clearly tell the user what Nix integration remains for them to do.

## Test Application

The application exists only to provide a realistic workload for the Nix experiments.

- Build the frontend with React and use pnpm for JavaScript package management.
- Build the backend with Python and use uv for Python project and dependency management.
- Keep the application's behavior and architecture simple; its specific domain is not important.
- Avoid unnecessary frameworks, infrastructure, abstractions, and features.
- Keep frontend and backend concerns clearly separated.

## General Working Style

- Prefer small, understandable changes.
- Do not expand the project scope beyond what the user requests.
- Verify application changes with the most relevant available checks.
