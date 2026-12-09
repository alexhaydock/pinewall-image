#!/usr/bin/env bash
set -euo pipefail

# Create extraction dir
extract_tmp="$(mktemp -d)"
oci_tmp="$(mktemp -d)"

# Ensure cleanup if the process exits
trap 'rm -rf "${extract_tmp}" "${oci_tmp}"' EXIT

# DEBUG: echo status
echo "Extracted cpio dir:" "${extract_tmp}"
echo "OCI dir:" "${oci_tmp}"

# Extract cpio initramfs (using fakeroot so we don't fail with mknod errors)
fakeroot -- cpio -idmv -D "${extract_tmp}" < "output/${BUILDNAME}_initramfs"

# Repack cpio as an OCI container
# (generates better results when we feed an OCI to Syft rather than a raw directory tree)
(
    cd ${oci_tmp}
    sloci-image --tar --entrypoint /sbin/init "${extract_tmp}" "oci:${BUILDNAME}"
)

# DEBUG: Check contents of $oci_tmp
ls -lah "${oci_tmp}"

# Feed OCI to Syft to generate a CycloneDX SBOM
syft ${oci_tmp}/oci-${BUILDNAME}-x86_64-linux.oci-image.tar \
    --from oci-archive \
    -o cyclonedx-json=output/${BUILDNAME}_sbom.json
