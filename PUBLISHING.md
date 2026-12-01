# C-News reader on GitHub Pages

This repository is the public source for the C-News reader site. It builds from a publication JSON file exported by the C-News Windows app.

## One-time setup

1. Use a dedicated public GitHub repository with `main` as the default branch. Copy in the deployment files, including `.github/workflows/publish.yml`.
2. In the repository, open **Settings → Pages** and set **Source** to **GitHub Actions**.
3. Review the publication in the Windows app. Choose **Export Publication** and name the file `YYYY-MM-DD_comment.json`, such as `2026-12-01_november-roundup.json`. Upload it to `publications-archive/` and commit it directly to `main`.
4. Open **Actions → Publish C-News** to check the build and deployment. Open the site URL from the deployment job after it succeeds.

## Update an edition

Import the live site's **Download Publication JSON** file or your latest local export into C-News. Add or edit issues, then preview and export. On GitHub, open **Code → publications-archive → Add file → Upload files**. Upload one dated publication JSON per commit to `main`. The most recently added or changed matching file wins, regardless of its date or comment. Use a new comment for a same-day correction to keep both files in the repository.

Existing dated publication files and `publication.json` at the repository root remain eligible in commit order. The live site's download is always named `publication.json`. To retry the latest upload, run **Publish C-News** manually on `main` from the Actions tab. To restore an earlier edition set, upload it to `publications-archive/` with a new dated filename. If validation fails, the deploy job does not run.

The public repo contains the reader build files and publication JSON. Keep the editor, test fixture, and local previews in the editor workspace.
