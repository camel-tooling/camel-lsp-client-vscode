#!/usr/bin/env bash
# Writes manifest.json, the SBOM of the extension: its production npm dependencies merged with
# camel-ls-sbom.json, the SBOM of the Camel Language Server that scripts/postinstall.js downloads.
# Needs cyclonedx-npm on the PATH and Linux x64, as in the Main CI and Release workflows.
set -euo pipefail

# cyclonedx-cli publishes no checksum file: this is the sha256 of its cyclonedx-linux-x64 asset.
CYCLONEDX_CLI_VERSION=0.33.1
CYCLONEDX_CLI_SHA256=bfc8b2538da86fe239bc53658bbb63c1c8c510a293c1e6891aa5bea5d3c58746

version=$(node -p "require('./package.json').version")
cli_dir=$(mktemp -d)
trap 'rm -rf "${cli_dir}"' EXIT

cyclonedx-npm --omit dev --output-file node-sbom.json

curl --proto '=https' --tlsv1.2 -sSfL -o "${cli_dir}/cyclonedx" \
	"https://github.com/CycloneDX/cyclonedx-cli/releases/download/v${CYCLONEDX_CLI_VERSION}/cyclonedx-linux-x64"
echo "${CYCLONEDX_CLI_SHA256}  ${cli_dir}/cyclonedx" | sha256sum --check --strict
chmod +x "${cli_dir}/cyclonedx"

"${cli_dir}/cyclonedx" merge --hierarchical --group com.github.camel-tooling --name vscode-apache-camel \
	--version "${version}" --input-files node-sbom.json camel-ls-sbom.json --output-file manifest.json
