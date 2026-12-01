$script:Utf8 = [Text.UTF8Encoding]::new($false, $true)
$script:Media = @{'.jpg'='image/jpeg';'.jpeg'='image/jpeg';'.png'='image/png';'.webp'='image/webp'}

function ConvertTo-NewsJson($Value) {
    ConvertTo-Json -InputObject $Value -Depth 40 -Compress
}

function New-NewsPublication {
    [pscustomobject][ordered]@{
        format='c-news-publication'; version=1
        tagline='Engineering, technology & the business around it.'
        announcements=''; issues=@()
    }
}

function ConvertFrom-NewsJson([string]$Json) {
    $options = @{InputObject=$Json.TrimStart([char]0xfeff)}
    if ($PSVersionTable.PSVersion -ge [version]'7.5') { $options.DateKind = 'String' }
    try { ConvertFrom-Json @options }
    catch { throw "Choose a valid JSON file. $($_.Exception.Message)" }
}

function Read-NewsJson([string]$Path, [int]$Limit = 20000000) {
    $file = Get-Item -LiteralPath $Path
    if ($file.Length -gt $Limit) { throw "The JSON file exceeds the $Limit byte limit." }
    ConvertFrom-NewsJson ([IO.File]::ReadAllText($file.FullName,$script:Utf8))
}

function Get-NewsText($Value, [int]$Limit, [string]$Field, [switch]$Required) {
    if ($null -eq $Value -and -not $Required) { return '' }
    if ($Value -isnot [string]) { throw "$Field must be text." }
    $result = $Value.Trim()
    if ($Required -and -not $result) { throw "Enter $Field." }
    if ($result.Length -gt $Limit) { throw "$Field can contain up to $Limit characters." }
    $result
}

function Get-NewsDate($Value, [string]$Field) {
    $parsed = [datetime]::MinValue
    if ($Value -isnot [string] -or -not [datetime]::TryParseExact($Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$parsed)) {
        throw "Enter a valid $Field (YYYY-MM-DD)."
    }
    $Value
}

function Get-NewsLink($InputLink) {
    [ordered]@{
        title = Get-NewsText $InputLink.title 180 'a link label' -Required
        url = Get-NewsUrl $InputLink.url
    }
}

function Get-NewsUrl($Value) {
    $valueText = Get-NewsText $Value 2048 'a URL' -Required
    $uri = $null
    if (-not [Uri]::TryCreate($valueText, 'Absolute', [ref]$uri) -or $uri.Scheme -ne 'https' -or $uri.UserInfo -or -not $uri.Host) { throw 'Use an HTTPS link without credentials.' }
    $valueText
}

function ConvertTo-NewsStory($Story) {
    $result = [ordered]@{ title = Get-NewsText $Story.title 200 'a headline' -Required }
    foreach ($name in @('category','summary')) {
        $text = Get-NewsText $Story.$name (@{category=80;summary=1400}[$name]) $name
        if ($text) { $result[$name] = $text }
    }
    $parts = $Story.body
    if ($parts -is [string]) { $parts = @($parts -split '\r?\n\s*\r?\n' | Where-Object { $_.Trim() }) }
    if ($parts -isnot [array] -or $parts.Count -lt 1 -or $parts.Count -gt 60) { throw 'Enter between 1 and 60 story paragraphs.' }
    $result.body = @(foreach ($part in $parts) { Get-NewsText $part 15000 'a story paragraph' -Required })
    if ($null -ne $Story.sources -and ($Story.sources -isnot [array] -or $Story.sources.Count -gt 24)) { throw 'Sources must be a list of up to 24 links.' }
    $result.sources = @(foreach ($link in $Story.sources) { Get-NewsLink $link })
    $when = $Story.happened
    if ($when -is [string]) { $when = @{start=$when} }
    if ($null -eq $when -and $Story.eventDate) { $when = @{start=$Story.eventDate} }
    if ($null -ne $when) {
        $start = Get-NewsDate $when.start 'Happened start'
        $result.happened = [ordered]@{start=$start}
        if ($null -ne $when.end) {
            $end = Get-NewsDate $when.end 'Happened end'
            if ($end -clt $start) { throw 'Happened end must be on or after the start.' }
            $result.happened.end = $end
        }
    }
    if ($null -ne $Story.image) {
        $image = [ordered]@{alt=Get-NewsText $Story.image.alt 240 'image alt text' -Required}
        if ($Story.image.url) { $image.url = Get-NewsUrl $Story.image.url }
        else {
            $asset = $Story.image.asset
            if ($asset.mediaType -cnotin @('image/jpeg','image/png','image/webp') -or $asset.base64 -isnot [string] -or
                $asset.base64.Length -lt 4 -or $asset.base64.Length -gt 1200000 -or $asset.base64.Length % 4 -ne 0 -or
                $asset.base64 -cnotmatch '^[A-Za-z0-9+/]+={0,2}$') { throw 'Use a valid embedded JPEG, PNG, or WebP image.' }
            $image.asset = [ordered]@{mediaType=$asset.mediaType;base64=$asset.base64}
        }
        if ($null -ne $Story.image.credit) { $image.credit = Get-NewsLink $Story.image.credit }
        $result.image = $image
    }
    [pscustomobject]$result
}

function ConvertTo-NewsIssue($Issue, [switch]$RequireComplete) {
    if (-not (Test-NewsVersionOne $Issue.schemaVersion)) { throw 'Use C-News issue schema version 1.' }
    $title = Get-NewsText $Issue.title 150 'an issue title' -Required:$RequireComplete
    $date = if ($RequireComplete -or $Issue.postedDate -cne '') { Get-NewsDate $Issue.postedDate 'Posted Date' } else { '' }
    if ($Issue.stories -isnot [array] -or $Issue.stories.Count -gt 60) { throw 'Stories must be a list of up to 60 stories.' }
    if ($RequireComplete -and $Issue.stories.Count -eq 0) { throw 'Add a story before saving the issue.' }
    $result = [pscustomobject][ordered]@{
        schemaVersion=1; title=$title; postedDate=$date
        weekInOneLine=Get-NewsText $Issue.weekInOneLine 1500 'The Week in Brief'
        stories=@(foreach ($story in $Issue.stories) { ConvertTo-NewsStory $story })
    }
    if ($script:Utf8.GetByteCount((ConvertTo-NewsJson $result)) -gt 1500000) { throw 'Use an issue under 1.5 MB. Consider using image links.' }
    $result
}

function Test-NewsVersionOne($Version) {
    ($Version -is [int] -or $Version -is [long] -or $Version -is [double] -or $Version -is [decimal]) -and $Version -eq 1
}

function ConvertTo-NewsPublication($Publication) {
    $fields = @('format','version','tagline','announcements','issues')
    if ($null -eq $Publication -or @($Publication.PSObject.Properties.Name | Where-Object { $_ -cnotin $fields }).Count -gt 0 -or
        $Publication.format -cne 'c-news-publication' -or -not (Test-NewsVersionOne $Publication.version) -or
        $Publication.issues -isnot [array] -or $Publication.announcements -isnot [string]) { throw 'Choose a C-News publication version 1 export.' }
    $seen = @{}
    $issues = @(foreach ($issue in $Publication.issues) {
        $clean = ConvertTo-NewsIssue $issue -RequireComplete
        if ($seen.ContainsKey($clean.postedDate)) { throw "More than one issue uses $($clean.postedDate)." }
        $seen[$clean.postedDate] = $true
        $clean
    })
    [pscustomobject][ordered]@{
        format='c-news-publication'; version=1
        tagline=Get-NewsText $Publication.tagline 300 'a tagline' -Required
        announcements=Get-NewsText $Publication.announcements 6000 'announcements'
        issues=@($issues | Sort-Object -Property postedDate -Descending)
    }
}

function Update-NewsIssue($Publication, $Issue, [string]$OriginalDate) {
    $clean = ConvertTo-NewsIssue $Issue -RequireComplete
    $remaining = @($Publication.issues | Where-Object { $_.postedDate -cne $OriginalDate })
    if (@($remaining | Where-Object { $_.postedDate -ceq $clean.postedDate }).Count) { throw "$($clean.postedDate) already has a saved issue." }
    [pscustomobject]@{format=$Publication.format;version=1;tagline=$Publication.tagline;announcements=$Publication.announcements;issues=@($remaining + $clean | Sort-Object postedDate -Descending)}
}

function Get-NewsPublicationJson($Publication) {
    $json = (ConvertTo-NewsJson (ConvertTo-NewsPublication $Publication)) + "`n"
    if ($script:Utf8.GetByteCount($json) -gt 20000000) { throw 'Use a publication under 20 MB.' }
    $json
}
