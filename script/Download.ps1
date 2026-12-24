#Requires -Version 7.6

$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true

$uri = "https://api.uupdump.net/listid.php"
$body = @{
    search     = "Windows 11, version 24H2 26100 amd64"
    sortByDate = 1
}
$result = Invoke-RestMethod -Uri $uri -Method "GET" -Body $body
$latest = $result.response.builds.PSObject.Properties.Value[0]

gh release list --exclude-drafts --json "tagName" |
ConvertFrom-Json | ForEach-Object {
    if ([version]$_.tagName -ge [version]$latest.build) {
        exit 0
    }
}

$uri = "https://uupdump.net/get.php?id=$($latest.uuid)&pack=0&edition=updateOnly&aria2=2"
aria2c $uri --dir="aria2" --out="update.txt" --conf-path="aria2\aria2.conf"
aria2c --input-file="aria2\update.txt" --dir="update" --conf-path="aria2\aria2.conf"
aria2c --input-file="aria2\download.txt" --conf-path="aria2\aria2.conf"

$date = [DateTimeOffset]::FromUnixTimeSeconds($latest.created).ToString('yyyy-MM-dd HH:mm:ss')
@"
Title: $($latest.title)
Build: $($latest.build)
Arch: $($latest.arch)
Date: $date UTC
UUID: $($latest.uuid)
"@ > release.txt

@"
title=$($latest.title)
build=$($latest.build)
"@ >> $env:GITHUB_OUTPUT
