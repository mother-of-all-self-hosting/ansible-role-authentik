# SPDX-FileCopyrightText: 2023, 2024 Aine
# SPDX-FileCopyrightText: 2023-2026 Slavi Pantaleev
# SPDX-FileCopyrightText: 2025 Guillaume MASSON
# SPDX-FileCopyrightText: 2025 Suguru Hirahara
#
# SPDX-License-Identifier: AGPL-3.0-or-later

# show help by default
default:
    @{{ just_executable() }} --list --justfile "{{ justfile() }}"

# mise (dev tool version manager)
mise_data_dir := env("MISE_DATA_DIR", justfile_directory() / "var/mise")
mise_trusted_config_paths := justfile_directory() / "mise.toml"
prek_home := env("PREK_HOME", justfile_directory() / "var/prek")
# Environment for project tools and Git hooks: mise and prek keep their data under var/ instead of global directories
mise_env := "env " + quote("MISE_DATA_DIR=" + mise_data_dir) + " " + quote("MISE_TRUSTED_CONFIG_PATHS=" + mise_trusted_config_paths) + " MISE_YES=1" + " " + quote("PREK_HOME=" + prek_home)

# Invokes mise with the project-local data directory
mise *args: _ensure_mise_data_directory
    @{{ mise_env }} mise {{ args }}

# Runs prek (pre-commit hooks manager) with the given arguments
prek *args: _ensure_mise_tools_installed
    @{{ mise_env }} mise exec -- prek {{ args }}

# Runs pre-commit hooks on staged files
prek-run-on-staged *args: _ensure_mise_tools_installed
    @{{ mise_env }} mise exec -- prek run {{ args }}

# Runs pre-commit hooks on all files
prek-run-on-all *args: _ensure_mise_tools_installed
    @{{ mise_env }} mise exec -- prek run --all-files {{ args }}

# Installs the git hooks for all worktrees. They use the mise shim, so they follow the prek version in mise.toml.
prek-install-git-pre-commit-hook: _ensure_mise_tools_installed
    @{{ mise_env }} mise exec -- prek install --scope repo --hook-command {{ quote(mise_env + " " + quote(mise_data_dir / "shims/prek")) }}

# Internal - ensures var/mise and var/prek directories exist
_ensure_mise_data_directory:
    @mkdir -p {{ quote(mise_data_dir) }} {{ quote(prek_home) }}

# Internal - ensures mise tools are installed
_ensure_mise_tools_installed: _ensure_mise_data_directory
    @{{ mise_env }} mise install --quiet
