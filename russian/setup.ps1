# Прописывает полный путь к переводу в override.cfg рядом с игрой.
$ErrorActionPreference = 'Stop'
$game = Split-Path -Parent $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $game 'Standard_Procedures.exe'))) {
    Write-Host 'Рядом нет Standard_Procedures.exe. Распакуйте архив в папку с игрой и запустите снова.' -ForegroundColor Red
    exit 1
}
$cfg = Join-Path $game 'override.cfg'
if ((Test-Path -LiteralPath $cfg) -and -not (Select-String -LiteralPath $cfg -SimpleMatch 'RussianTranslation' -Quiet)) {
    Write-Host 'В папке игры уже есть чужой override.cfg, я его не трогаю.' -ForegroundColor Red
    exit 1
}
$script = (Join-Path $PSScriptRoot 'russian.gd').Replace('\', '/')
$text = "[autoload]`n`nRussianTranslation=`"*$script`"`n"
[IO.File]::WriteAllText($cfg, $text, (New-Object Text.UTF8Encoding $false))
Write-Host 'Готово! Запускайте игру, она будет на русском.' -ForegroundColor Green
