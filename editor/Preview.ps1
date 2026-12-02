function ConvertTo-NewsHtmlText($Value) { [Net.WebUtility]::HtmlEncode([string]$Value) }
function Open-NewsPreviewPage([string]$File) { Start-Process -FilePath $File }
function Format-NewsDate([string]$Value) {
    [datetime]::ParseExact($Value,'yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture).ToString('MMMM d, yyyy',[Globalization.CultureInfo]::GetCultureInfo('en-US'))
}

function Get-NewsStoryHtml($Story, [int]$Position, [switch]$Expanded) {
    $category = if ($Story.category) { "<p class='eyebrow'>$(ConvertTo-NewsHtmlText $Story.category)</p>" }
    $summary = if ($Story.summary) { "<p class='summary'>$(ConvertTo-NewsHtmlText $Story.summary)</p>" }
    $when = if ($Story.happened) {
        $date = Format-NewsDate $Story.happened.start
        if ($Story.happened.end -and $Story.happened.end -ne $Story.happened.start) {
            $date += ' &ndash; ' + (Format-NewsDate $Story.happened.end)
        }
        "<p class='issue-date'>Happened <time datetime='$(ConvertTo-NewsHtmlText $Story.happened.start)'>$date</time></p>"
    }
    $compactMeta = if ($category -or $when) {
        "<div class='issue-compact-meta'>$category$when</div>"
    }
    $image = if ($Story.image) {
        $src = if ($Story.image.url) { $Story.image.url } else { "data:$($Story.image.asset.mediaType);base64,$($Story.image.asset.base64)" }
        $credit = if ($Story.image.credit) { "<figcaption><a href='$(ConvertTo-NewsHtmlText $Story.image.credit.url)' rel='noreferrer'>$(ConvertTo-NewsHtmlText $Story.image.credit.title)</a></figcaption>" }
        "<figure class='issue-image'><img src='$(ConvertTo-NewsHtmlText $src)' alt='$(ConvertTo-NewsHtmlText $Story.image.alt)' loading='lazy'>$credit</figure>"
    }
    $links = if (@($Story.sources).Count) {
        $items = @(foreach ($link in $Story.sources) { "<li><a href='$(ConvertTo-NewsHtmlText $link.url)' rel='noreferrer'>$(ConvertTo-NewsHtmlText $link.title)</a></li>" }) -join ''
        "<section class='issue-sources' aria-label='Sources'><h3>Sources</h3><ul>$items</ul></section>"
    }
    $paragraphs = @(foreach ($part in $Story.body) { "<p>$(ConvertTo-NewsHtmlText $part)</p>" }) -join ''
    $open = if ($Expanded) { ' open' }
    @"
<article id="story-$Position" tabindex="-1" class="storycard issue-story">$compactMeta$category<h2>$(ConvertTo-NewsHtmlText $Story.title)</h2>$summary$when$image
<details$open><summary><span class="collapsed-label">Read Story</span><span class="expanded-label">Collapse Story</span></summary>
<div class="issue-story-body">$paragraphs</div>$links</details></article>
"@
}

function Get-NewsReadingHtml($Publication, $Issue, [string]$Root) {
    $main = '<section class="empty"><h1>No Issues Yet</h1></section>'
    $contents = ''
    if ($Issue) {
        $brief = if ($Issue.weekInOneLine) { "<section class='issue-brief'><h2>The Week in Brief</h2><p>$(ConvertTo-NewsHtmlText $Issue.weekInOneLine)</p></section>" }
        $stories = @(for ($i=0; $i -lt $Issue.stories.Count; $i++) { Get-NewsStoryHtml $Issue.stories[$i] ($i+1) }) -join "`n"
        $main = "<header class='issue-heading'><h1>$(ConvertTo-NewsHtmlText $Issue.title)</h1><p class='issue-date'>Posted <time datetime='$($Issue.postedDate)'>$(Format-NewsDate $Issue.postedDate)</time></p></header>$brief$stories"
        if ($Issue.stories.Count) {
            $jump = @(for ($i=0; $i -lt $Issue.stories.Count; $i++) { "<li><a href='#story-$($i+1)'>$(ConvertTo-NewsHtmlText $Issue.stories[$i].title)</a></li>" }) -join ''
            $contents = "<section class='sidebarsection issue-contents'><h2>In This Issue</h2><ul>$jump</ul></section>"
        }
    }
    $announcement = if ($Publication.announcements) {
        "<section class='sidebarsection issue-announcements'><div class='asideheading'><h2>Announcements</h2></div><p class='announcement'>$(ConvertTo-NewsHtmlText $Publication.announcements)</p></section>"
    }
    $recent = @(foreach ($edition in ($Publication.issues | Where-Object { $_.postedDate -ne $Issue.postedDate } | Select-Object -First 3)) {
        "<a class='headline' href='${Root}issues/$($edition.postedDate)/index.html'><small>$(Format-NewsDate $edition.postedDate)</small>$(ConvertTo-NewsHtmlText $edition.title)</a>"
    }) -join ''
    "<main id='main' class='columns issue-columns'><div class='issue-feed'>$main</div><aside aria-label='Issue Sidebar'>$announcement$contents<section class='sidebarsection recent-editions'><h2>Recent Editions</h2>$recent</section></aside></main>"
}

function Get-NewsArchiveHtml($Publication) {
    $items = @(foreach ($issue in $Publication.issues) {
        $brief = if ($issue.weekInOneLine) { "<p class='muted'>$(ConvertTo-NewsHtmlText $issue.weekInOneLine)</p>" }
        "<li><time datetime='$($issue.postedDate)'>$(Format-NewsDate $issue.postedDate)</time><div><h2><a href='../issues/$($issue.postedDate)/index.html'>$(ConvertTo-NewsHtmlText $issue.title)</a></h2>$brief</div></li>"
    }) -join ''
    $list = if ($items) { "<ol>$items</ol>" } else { '<p class="muted">No saved issues yet.</p>' }
    "<main id='main' class='issue-archive'><h1>Issue Archive</h1>$list</main>"
}

function Get-NewsPageHtml($Publication, [string]$Title, [string]$Root, [string]$Content, [string]$Current,
        [switch]$IncludeDownload, [switch]$ReadingOptions) {
    $homeMark = if ($Current -eq 'home') { " aria-current='page'" }
    $archiveMark = if ($Current -eq 'archive') { " aria-current='page'" }
    $download = if ($IncludeDownload) { "<a href='${Root}publication.json' download='publication.json'>Download Publication JSON</a>" }
    $controls = if ($ReadingOptions) {
        @"
<div class="issue-nav-actions issue-reading-options" hidden>
  <button type="button" id="toggle-compact">Collapse</button>
  <label for="story-text-size">Text Size</label>
  <select id="story-text-size"><option value="100">100%</option><option value="115">115%</option><option value="130">130%</option></select>
</div><script src="${Root}reader.js" defer></script>
"@
    }
    @"
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex"><meta name="referrer" content="no-referrer">
<title>$(ConvertTo-NewsHtmlText $Title) | C-News</title><link rel="stylesheet" href="${Root}reader.css"><link rel="icon" href="${Root}favicon.svg"></head>
<body><div class="shell issue-shell"><a class="issue-skip" href="#main">Skip to Content</a>
<header class="masthead"><a class="wordmark" href="${Root}index.html" aria-label="C-News Home">C-News<span class="period">.</span></a><p class="tagline"><span>$(ConvertTo-NewsHtmlText $Publication.tagline)</span></p></header>
<nav class="issue-nav" aria-label="Publication"><div class="issue-nav-links"><a href="${Root}index.html"$homeMark>Latest Issue</a><a href="${Root}archive/index.html"$archiveMark>Archive</a></div>$controls</nav>
$Content
<footer><strong>C-News<span class="period">.</span></strong>$download<span>Developed using ChatGPT by Decker Stokes</span></footer></div></body></html>
"@
}

function Write-NewsReaderSite([string]$Reader, [string]$Assets, $Publication, [string]$Date, $Story, [byte[]]$PublicationDownload) {
    $includeDownload = $null -ne $PublicationDownload
    [void][IO.Directory]::CreateDirectory((Join-Path $reader 'archive'))
    $homePath = Join-Path $reader 'index.html'
    $archivePath = Join-Path $reader 'archive/index.html'
    $selected = $homePath
    $latest = $Publication.issues | Select-Object -First 1
    $content = if ($Story) {
        '<main id="main" class="issue-archive"><h1>Story Preview</h1>' + (Get-NewsStoryHtml $Story 1 -Expanded) + '</main>'
    } else { Get-NewsReadingHtml $Publication $latest '' }
    $title = if ($Story) { 'Story Preview' } elseif ($latest) { $latest.title } else { 'Latest Issue' }
    $homeOptions = -not $Story -and $latest.stories.Count -gt 0
    [IO.File]::WriteAllText($homePath,(Get-NewsPageHtml $Publication $title '' $content 'home' -IncludeDownload:$includeDownload -ReadingOptions:$homeOptions),$script:Utf8)
    [IO.File]::WriteAllText($archivePath,(Get-NewsPageHtml $Publication 'Issue Archive' '../' (Get-NewsArchiveHtml $Publication) 'archive' -IncludeDownload:$includeDownload),$script:Utf8)
    foreach ($issue in $Publication.issues) {
        $issueFolder = Join-Path $reader "issues/$($issue.postedDate)"
        [void][IO.Directory]::CreateDirectory($issueFolder)
        $file = Join-Path $issueFolder 'index.html'
        [IO.File]::WriteAllText($file,(Get-NewsPageHtml $Publication $issue.title '../../' (Get-NewsReadingHtml $Publication $issue '../../') '' -IncludeDownload:$includeDownload -ReadingOptions:($issue.stories.Count -gt 0)),$script:Utf8)
        if ($Date -eq $issue.postedDate) { $selected = $file }
    }
    $css = @(foreach ($file in @('globals.css','issues.css')) { [IO.File]::ReadAllText((Join-Path $Assets $file),$script:Utf8) }) -join "`n"
    [IO.File]::WriteAllText((Join-Path $reader 'reader.css'),$css,$script:Utf8)
    [IO.File]::Copy((Join-Path $Assets 'favicon.svg'),(Join-Path $reader 'favicon.svg'))
    [IO.File]::Copy((Join-Path $Assets 'reader.js'),(Join-Path $reader 'reader.js'))
    if ($includeDownload) { [IO.File]::WriteAllBytes((Join-Path $reader 'publication.json'),$PublicationDownload) }
    $selected
}

function New-NewsPreview([string]$Directory, [string]$Assets, $Publication, [string]$Date, $Story) {
    $folder = Join-Path $Directory ('preview-' + [guid]::NewGuid())
    $download = if (-not $Story) { $script:Utf8.GetBytes((Get-NewsPublicationJson $Publication)) }
    Write-NewsReaderSite $folder $Assets $Publication -Date $Date -Story $Story -PublicationDownload $download
}
