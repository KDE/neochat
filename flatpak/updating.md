<!-- SPDX-FileCopyrightText: 2026 Tobias Fella <tobias.fella@kde.org>
     SPDX-License-Identifier: CC0-1.0 -->
     
# Updating rust flatpak dependencies

Assuming libQuotient sources in a folder next to the neochat sources and `https://raw.githubusercontent.com/flatpak/flatpak-builder-tools/refs/heads/master/cargo/flatpak-cargo-generator.py` in the the user's home folder:

1. In `libquotient/Quotient/crypto-sdk`:
    ```
    cargo update
    ```
2. In `neochat`
    ```
    ~/flatpak-cargo-generator.py ../libquotient/Quotient/crypto-sdk/Cargo.lock -o flatpak/generated-sources.json
    ```

## cxxbridge-cmd

1. Download the crate from https://crates.io/api/v1/crates/cxxbridge-cmd/1.0.205/download (subsitute with the requested cxx version, it should be obvious from the logs.) Extract it, and take its `Cargo.lock` out.

2. Then run the following, assuming your `Cargo.lock` is in `~/Downloads`:
    ```
    ~/flatpak-cargo-generator.py ~/Downloads/Cargo.lock -o flatpak/cxxbridge-cmd-generated-sources.json
    ```
