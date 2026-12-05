variable "GITHUB_SHA" { default = "" }

variable "IMAGES" {
  default = {
    base    = { name = "zarya", description = "zarya, with every package from ghcr.io/muqtxdir/zarya-oci." }
    builder = { name = "zarya-builder", description = "zarya with debian's package build tools, for building zarya's own packages." }
  }
}

function "oci_labels" {
  params = [variant, release]
  result = {
    for key, value in {
      "org.opencontainers.image.title"       = IMAGES[variant].name
      "org.opencontainers.image.description" = IMAGES[variant].description
      "org.opencontainers.image.version"     = release
      "org.opencontainers.image.url"         = "https://github.com/Muqtxdir/zarya"
      "org.opencontainers.image.source"      = "https://github.com/Muqtxdir/zarya"
      "org.opencontainers.image.revision"    = GITHUB_SHA
      "org.opencontainers.image.vendor"      = "Muqtxdir"
      "org.opencontainers.image.authors"     = "https://github.com/Muqtxdir"
    } : key => value if value != ""
  }
}

# named <image>-<release>, e.g. zarya-lts and zarya-builder-lts
target "default" {
  name   = "${IMAGES[variant].name}-${release}"
  matrix = {
    variant = ["base", "builder"]
    release = [
      "lts",
      "latest",
    ]
  }

  context    = ".."
  dockerfile = "container-images/Dockerfile"
  target     = variant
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
    "ghcr.io/muqtxdir/${IMAGES[variant].name}:${release}-${split("/", BAKE_LOCAL_PLATFORM)[1]}",
    "quay.io/muqtxdir/${IMAGES[variant].name}:${release}-${split("/", BAKE_LOCAL_PLATFORM)[1]}",
  ]
  labels      = oci_labels(variant, release)
  annotations = [for key, value in oci_labels(variant, release) : "manifest:${key}=${value}"]
}
