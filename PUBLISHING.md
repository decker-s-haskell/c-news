# Publishing C-News

[Read the live edition](https://decker-s-haskell.github.io/c-news/).

- [active-publication/](https://github.com/decker-s-haskell/c-news/tree/main/active-publication) holds the one complete publication JSON that GitHub Pages reads.
- [archived-publications/](https://github.com/decker-s-haskell/c-news/tree/main/archived-publications) holds older complete exports. Changes confined to that folder do not trigger publishing.

## Publish a new export

1. Open the live site's **Download Publication JSON** in the Windows C-News editor. Edit, preview, then **Export Publication** as `YYYY-MM-DD_comment.json`.
2. On GitHub, choose **Code**, open the **main** branch picker, and create a branch such as `publish-december-roundup` from **main**.
3. On your new branch, move the current JSON from **active-publication** to **archived-publications** using the steps below. Upload the new export using **active-publication → Add file → Upload files** and commit it to your branch. Wait for GitHub to finish processing and check that the file appears in the folder.
4. Open a pull request from your branch into **main**. In **Files changed**, verify that the old export moved to the archive and the active folder will contain exactly one JSON. Merge to publish both changes together.
5. Open **Actions → Publish C-News** and wait for the build and deployment to pass. Check the live issue and its **Download Publication JSON**.

## Move a file on GitHub

1. Switch to your working branch and open the file. Click the pencil icon, **Edit this file**.
2. In the filename box, press **Home**, then **Backspace** to move up one folder. GitHub puts the old folder name into the filename box. Repeat **Home**, then **Backspace** if you need to move up another level.
3. Select all text in the filename box. Type the full destination path, such as `archived-publications/2026-12-01_november-roundup.json`. The slash moves the folder into the breadcrumb. Check that the intended folder and filename are both correct. To restore a file, use `active-publication/` as the destination.
4. Click **Commit changes** and commit to the working branch. When swapping the live publication, finish both moves on that branch before merging.

## Delete an archived export

Open the file under **archived-publications**. Choose **⋯ (More file actions) → Delete file → Commit changes**. You can commit this archive-only change directly to **main**. Previous versions remain in Git history.

## Restore a previous publication

Use the same branch and pull request process. Move the current export to the archive and the chosen older export into **active-publication**. If the active folder contains zero or multiple JSON files, or its export fails validation, the workflow stops and the last successful release stays live.

For a new repository, set **Settings → Pages → Source** to **GitHub Actions**. To rebuild the active publication without changing files, run **Publish C-News** manually from **Actions** on **main**.
