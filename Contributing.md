## How to start development

- call `npm install`
- right-click on the package.json and call `install dependencies`
- go to `Run and Debug` perspective (Ctrl+Shift+D)
- select `Launch Camel LSP client Extension`
- click on the "green arrow"

When testing new version of the Camel Language Server, just replace the jar in `jars` folder respecting the name `language-server.jar`

## How to provide a new version on VS Code Marketplace and Open VSX Registry

- Check that the version in package.json has not been published yet
  - If already published:
    - Run `npm version --no-git-tag-version patch` so that the version is updated
    - Push changes in a PR
    - Wait for PR to be merged
- Point to a release version of Camel Language Server. During development it can point to snapshots but for release it must be a released version.
  - The version used is mentioned in [scripts/postinstall.js](scripts/postinstall.js)
  - If a new release of Camel Language Server must be done, see [how to release it documentation](https://github.com/camel-tooling/camel-language-server/blob/main/Contributing.md#how-to-release)
  - To update the version from a SNAPSHOT to a released version, the Maven repository must be updated. You can check the file history to see how it was done.
- Check that a required reviewer of the `release` environment (_Settings_ > _Environments_) is available
- Create a tag
- Push the tag to `camel-tooling/camel-lsp-client-vscode` repository
- Run the [Release workflow](https://github.com/camel-tooling/camel-lsp-client-vscode/actions/workflows/release.yml) on the tag (_Use workflow from_ > _Tags_) with _publishToMarketPlace_ and _publishToOVSX_ checked
- When the _publish_ job is waiting for the `release` environment, the VSIX can be downloaded from the run's artifacts and tested a last time: Extensions view > `...` > _Install from VSIX..._
- For a required reviewer of the `release` environment: click _Review deployments_ in the run and approve it
- Wait few minutes and check that it has been published on [VS Code Marketplace](https://marketplace.visualstudio.com/items?itemName=redhat.vscode-apache-camel) and [Open VSX Marketplace](https://open-vsx.org/extension/redhat/vscode-apache-camel)
- Prepare next iteration:
  - Run `npm version --no-git-tag-version patch` to update the version
  - Push changes in a PR
  - Follow PR until it is approved/merged
- It is often interesting to move to next SNAPSHOT version of the Camel Language Server

Publishing uses trusted publishing: the VS Code Marketplace and the Open VSX Registry accept an OIDC token from the `release.yml` workflow in the `release` environment of this repository, so no access token is stored. Renaming the workflow file or the environment needs the trusted publisher registrations updated by an owner of the `redhat` publisher.
