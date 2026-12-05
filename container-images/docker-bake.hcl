variable "GITHUB_SHA" { default = "" }

function "oci_labels" {
  params = [release]
  result = {
    for key, value in {
      "org.opencontainers.image.title"       = "zarya"
      "org.opencontainers.image.description" = "zarya, with every package from ghcr.io/muqtxdir/zarya-oci."
      "org.opencontainers.image.version"     = release
      "org.opencontainers.image.url"         = "https://github.com/Muqtxdir/zarya"
      "org.opencontainers.image.source"      = "https://github.com/Muqtxdir/zarya"
      "org.opencontainers.image.revision"    = GITHUB_SHA
      "org.opencontainers.image.vendor"      = "Muqtxdir"
      "org.opencontainers.image.authors"     = "https://github.com/Muqtxdir"
    } : key => value if value != ""
  }
}

target "default" {
  name   = "zarya-${release}"
  matrix = {
    release = [
      "stable",
      "testing",
    ]
  }

  context    = ".."
  dockerfile = "container-images/Dockerfile"
  contexts = {
    mkosi-image       = "docker-image://ghcr.io/slipstage/images/mkosi:latest"
    apt-transport-oci = "https://github.com/Muqtxdir/apt-transport-oci.git#fix/mirror-sources"
    release = release
  }

  pull = true
  no-cache-filter = ["rootfs"]
  entitlements = ["security.insecure"]
  attest = ["type=provenance,disabled=true"]

  tags = [
    "ghcr.io/muqtxdir/zarya:${release}-${split("/", BAKE_LOCAL_PLATFORM)[1]}",
    "quay.io/muqtxdir/zarya:${release}-${split("/", BAKE_LOCAL_PLATFORM)[1]}",
  ]
  labels      = oci_labels(release)
  annotations = [for key, value in oci_labels(release) : "manifest:${key}=${value}"]
}
