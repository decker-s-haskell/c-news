# C-News reader on GitHub Pages

This repository is the public source for the C-News reader site. It builds from one file, `publication.json`, exported by the C-News Windows app.

## One-time setup

1. Use a dedicated public GitHub repository with `main` as the default branch. Copy in the deployment files, including `.github/workflows/publish.yml`.
2. In the repository, open **Settings → Pages** and set **Source** to **GitHub Actions**.
3. Review the real publication in the Windows app. Choose **Export Publication** and add that export to the root of the repository as `publication.json`. Commit it to `main`.
4. Open **Actions → Publish C-News** to check the build and deployment. Open the site URL from the deployment job after it succeeds.

## Update an edition

Import the live site's **Download Publication JSON** file or your latest local export into C-News. Add or edit issues, then preview and export. In the repository, replace `publication.json` and commit to `main`. GitHub builds and deploys the reader, including the downloadable JSON for that release.

To retry the current publication, run **Publish C-News** manually on `main` from the Actions tab. To restore an earlier edition set, commit the earlier `publication.json` again. If validation fails, the deploy job does not run.

The public repo contains the reader build files and publication JSON. Keep the editor, test fixture, and local previews in the editor workspace.
