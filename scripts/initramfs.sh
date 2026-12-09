#!/usr/bin/env bash
set -euo pipefail

# Create build and rebuild tempdirs
build_tmp="$(mktemp -d)"
extract_tmp="$(mktemp -d)"

# Ensure cleanup if the process exits
trap 'rm -rf "${build_tmp}" "${extract_tmp}"' EXIT

# DEBUG: echo status
echo "Build dir: ${build_tmp}"
echo "Extracted cpio dir:" "${extract_tmp}"

# Build cpio file
#
# I previously used build-minirootfs here to build a tar-based
# minirootfs and then unpacked-and-repacked it for the final
# image, but there's an undocumented `build-cpio` command in
# apko that we can use to do this more robustly:
# https://github.com/chainguard-dev/apko/pull/1177
##apko build-cpio --lockfile apko.lock image.yaml ${build_tmp}/initramfs
apko build-cpio pinewall.yaml "${build_tmp}/initramfs"

# Extract cpio file, repack it as an OCI image and then
# generate a CycloneDX based SBOM using Syft
cpio -idmv -D "${extract_tmp}" < "${build_tmp}/initramfs"
(
    cd ${build_tmp}
    sloci-image --tar --entrypoint /sbin/init "${extract_tmp}" "oci:${BUILDNAME}"
)
syft ${build_tmp}/oci-${BUILDNAME}-x86_64-linux.oci-image.tar \
    --from oci-archive \
    -o cyclonedx-json=output/${BUILDNAME}_sbom.json

# Compress initramfs with_initramfs.zstd
# (Without doing this we seemingly can't boot the UKI in QEMU using
# the -kernel argument)
zstd -f -19 "${build_tmp}/initramfs" -o "output/${BUILDNAME}_initramfs.zst"
