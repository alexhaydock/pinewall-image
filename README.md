# pinewall-image

This repository houses the image builder for my [Pinewall](https://github.com/alexhaydock/pinewall/) project.

It builds UKI images based that are ready-to use by injecting config at runtime using EFI variables, which are read by my [pinewall-init](https://github.com/alexhaydock/pinewall-init/) service.

It relies on the custom kernel builds I publish as part of the [pinewall-kernel](https://github.com/alexhaydock/pinewall-kernel/) repo.

Each release is accompanied by a CycloneDX based SBOM, published alongside the image as a release artefact.
