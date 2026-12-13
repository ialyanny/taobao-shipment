# 免切分支部署腳本（專為 Google 雲端硬碟多 Agent 協作設計）
# 說明：不在雲端硬碟目錄內執行 git checkout gh-pages（避免 Google Drive 鎖定 .git/index.lock），
#       改於系統暫存資料夾拉取 gh-pages 並同步靜態 PWA 檔案後推送。
$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$RemoteUrl = (git -C $RepoRoot remote get-url origin).Trim()
$MasterSha = (git -C $RepoRoot rev-parse --short HEAD).Trim()
$TempDir = Join-Path $env:TEMP ("taobao-gh-pages-" + [guid]::NewGuid().ToString("N").Substring(0, 8))

try {
  Write-Host "[1/3] Cloning gh-pages branch to temp dir: $TempDir"
  git clone --branch gh-pages --single-branch --depth 1 $RemoteUrl $TempDir
  if ($LASTEXITCODE -ne 0) { throw "git clone gh-pages failed" }

  $Files = @('index.html', 'sw.js', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png', 'apple-touch-icon.png')
  foreach ($f in $Files) {
    $Src = Join-Path $RepoRoot $f
    if (Test-Path -LiteralPath $Src) {
      Copy-Item -LiteralPath $Src -Destination (Join-Path $TempDir $f) -Force
    }
  }
  foreach ($old in @('tb-bookmarklet.js', 'tb-import-mobile.js')) {
    $OldPath = Join-Path $TempDir $old
    if (Test-Path -LiteralPath $OldPath) {
      Remove-Item -LiteralPath $OldPath -Force
    }
  }

  git -C $TempDir add -A
  git -C $TempDir diff --cached --quiet
  if ($LASTEXITCODE -eq 0) {
    Write-Host "[2/3] gh-pages already matches local PWA files. Nothing to push."
  } else {
    Write-Host "[2/3] Committing and pushing gh-pages (from master $MasterSha)..."
    git -C $TempDir commit -m "deploy: sync PWA from master ($MasterSha)"
    if ($LASTEXITCODE -ne 0) { throw "git commit on gh-pages failed" }
    git -C $TempDir push origin gh-pages
    if ($LASTEXITCODE -ne 0) { throw "git push origin gh-pages failed" }
  }
  Write-Host "[3/3] Done! gh-pages is up to date."
} finally {
  if (Test-Path -LiteralPath $TempDir) {
    Remove-Item -LiteralPath $TempDir -Recurse -Force -ErrorAction SilentlyContinue
  }
}
