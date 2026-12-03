# C-News editor and publishing guide

[Read C-News](https://decker-s-haskell.github.io/c-news/) · [GitHub repository](https://github.com/decker-s-haskell/c-news)

The Windows editor works with one publication at a time. A complete publication contains the issues, tagline, and announcements. GitHub Pages builds the reader from the one full publication JSON in `active-publication/` on `main`.

## Edit and preview on Windows

1. Double-click **Open C-News.cmd** in the local `git-c-news/` folder.
2. Choose **Import Publication**. Open the live site's **Download Publication JSON** to start with what readers see, or select your saved local export to continue a draft. **Start Empty** opens a new publication.
3. To add an issue, choose **Create Issue → Replace Issue from JSON → Choose File**. To edit an existing issue, open it from **Latest Issue** or **Archive** and click **Edit Issue**. Use **Append Stories from JSON** to add only the supplied stories in order. **Export JSON** in the Issue Editor saves just that issue.
4. Edit details or reorder stories, then click **Apply to Publication**. Each issue needs a distinct Posted Date. The reader lists issues newest first. The tagline and announcements have separate **Edit** links.
5. Use **Preview Website** to open the reader locally. Use **Export Publication** to save the complete file as `YYYY-MM-DD_comment.json`. The editor starts at the import screen each time, so reopen the saved export to resume editing.

## Store JSON locally

These folders are relative to the local `git-c-news/` project.

| Folder | Contents |
| --- | --- |
| `publications/issues/` | Individual issue files for the Issue Editor |
| `publications/exports/` | Full Windows editor exports, ready to review or publish |
| `publications/github-backups/` | Original GitHub exports and checksum manifests |

In Codex, use `$c-news-manage` to research, draft, validate, edit, preview, or organize files. A request to **publish a named full export** can also carry out the GitHub steps and verify the reader. The skill asks before uploading an export containing internal company material or private-source links to the public repository.

## Publish on GitHub

Files uploaded to this public repository can be opened even if they are on a branch or the build fails. Review the exact export for public release before uploading.

1. In **Code**, open the **main** branch dropdown and create a branch from **main**, such as `publish-next-issue`.
2. On your branch, [move](#move-or-delete-a-file-on-github) the previous active JSON into `archived-publications/`. In `active-publication/` choose **Add file → Upload files** and commit the replacement to your branch. Wait for the file to appear. If the upload stays on **Processing**, check the branch before retrying. GitHub's **Create new file** editor can also save a validated text JSON.
3. Open a pull request into **main**. In **Files changed**, confirm that `active-publication/` will contain exactly one valid full publication JSON. Merge the complete swap.
4. Check **Actions → Publish C-News** for the merge commit. If no run appears, choose **Run workflow** on **main** after checking that the intended file is still active. Wait for a successful build and deployment, then verify the homepage, Issue Archive, and publication download.

A build with zero active JSON files, multiple active JSON files, or invalid JSON fails. The reader continues serving the last successful deployment. Check the branch files, the workflow run for their commit, and the actual reader as separate states.

## Move or delete a file on GitHub

- To move a file, open it on the intended branch and click the pencil icon. In the filename box, press **Home → Backspace** to move up a folder. Select all and type the full destination path, including the filename. Check the breadcrumb, then click **Commit changes**.
- To delete an archived export, use **⋯ → Delete file → Commit changes**. Deletion from the current repository keeps the old file in Git history. Archive-only changes do not deploy the reader. To replace or remove an active file, prepare the complete reader change on a branch before merging.

## Restore or take down a publication

- **Restore** a previous version by activating the validated older full export in a branch and publishing that change. Check the reader afterward.
- **Take down an issue** by publishing a full replacement that omits it and preserves the other issues. Check the Issue Archive and the old issue URL. If the material also needs to leave the current public repository, remove the affected files from its current tree and account for Git history separately.
- **Take down the whole publication** by first deciding what readers should see in its place, such as an older edition or an empty reader.

## Local development and staging

From the local `git-c-news/` folder:

- **Windows editor smoke test:** `powershell.exe -NoProfile -STA -File .\C-News.ps1 -SmokeTest`.
- **Local reader build with PowerShell 7:** `./Build-Site.ps1 -PublicationPath ./tests/fixtures/recovery-publication.json -OutputDirectory ./_site`. Choose a new output folder and open its `index.html`. You can use your own full export in place of the fixture.
- **Stage files for a new Pages repository:** `./pages/Prepare-PagesRepo.ps1 -OutputDirectory ./pages/.local/github-pages`. On that repository set **Settings → Pages → Source → GitHub Actions**, then place one approved export in its active folder.

The local source is grouped in `editor/`, `assets/`, `pages/`, `tests/`, and `skill/`. The staging script copies an explicit list of public reader and workflow files.
