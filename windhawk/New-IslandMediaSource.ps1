param(
    [Parameter(Mandatory)] [string]$Source,
    [Parameter(Mandatory)] [string]$Output
)

$ErrorActionPreference = 'Stop'
$sourceText = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $Source)).Replace("`r`n", "`n")
$version = [regex]::Match($sourceText, '(?m)^// @version[ \t]+(1\.0\.(?:0|15))[ \t]*$').Groups[1].Value
if ($sourceText -notmatch '(?m)^// @id\s+island-media-controls\s*$' -or !$version -or
    $sourceText.Contains('static std::wstring ChargeStripReadings()')) {
    throw 'Use the original Island Media Controls 1.0.0 or 1.0.15 source.'
}

function Insert-Once([string]$Text, [string]$Anchor, [string]$Replacement) {
    $index = $Text.IndexOf($Anchor, [StringComparison]::Ordinal)
    if ($index -lt 0 -or $Text.IndexOf($Anchor, $index + $Anchor.Length, [StringComparison]::Ordinal) -ge 0) {
        throw "Expected exactly one source anchor: $Anchor"
    }
    $Text.Substring(0, $index) + $Replacement + $Text.Substring($index + $Anchor.Length)
}

$additions = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'IslandReadings.inc'))
$anchor = if ($version -eq '1.0.15') { 'void SyncIslandPlacementVisibility() {' } else { 'void SyncIslandOverlayVisibility() {' }
$sourceText = Insert-Once $sourceText $anchor "[[clang::no_destroy]] static StackPanel chargeStripItems{nullptr};`nstatic constexpr double chargeStripWidth = 122.0;`nstatic constexpr double chargeStripReservation = 116.0;`nstatic bool ChargeStripVisible() { return chargeStripItems && chargeStripItems.Visibility() == Visibility::Visible; }`n`n$anchor"
if ($version -eq '1.0.0') {
$anchor = '        g_playerGrid.Visibility() == xaml::Visibility::Visible && g_playerGrid.Opacity() > 0.001;'
$sourceText = Insert-Once $sourceText $anchor '        (ChargeStripVisible() || (g_playerGrid.Visibility() == xaml::Visibility::Visible && g_playerGrid.Opacity() > 0.001));'
$anchor = '    if (g_islandPlacementPopup.IsHitTestVisible() != g_playerGrid.IsHitTestVisible())'
$sourceText = Insert-Once $sourceText "$anchor`n        g_islandPlacementPopup.IsHitTestVisible(g_playerGrid.IsHitTestVisible());" "    bool hitTest = ChargeStripVisible() || g_playerGrid.IsHitTestVisible();`n    if (g_islandPlacementPopup.IsHitTestVisible() != hitTest)`n        g_islandPlacementPopup.IsHitTestVisible(hitTest);"
}
$anchor = 'void UpdateRuntimeLayout(HWND hwnd,'
$sourceText = Insert-Once $sourceText $anchor "$additions`n$anchor"
$anchor = '                     g_settings.marginLeft + g_settings.marginRight);'
$sourceText = Insert-Once $sourceText $anchor '                     g_settings.marginLeft + g_settings.marginRight + (ChargeStripVisible() ? chargeStripReservation : 0));'
$anchor = '        g_settings.marginLeft + g_settings.marginRight);'
$sourceText = Insert-Once $sourceText "`n$anchor" "`n        g_settings.marginLeft + g_settings.marginRight + (ChargeStripVisible() ? chargeStripReservation : 0));"
if ($version -eq '1.0.15') {
    $anchor = '        controls::Canvas::SetTop(g_playerGrid, y);'
    $sourceText = Insert-Once $sourceText $anchor @'
        controls::Canvas::SetTop(g_playerGrid, y);
    if (ChargeStripVisible()) {
        controls::Canvas::SetLeft(chargeStripItems, x + g_playerGrid.Width() + 11);
        controls::Canvas::SetTop(chargeStripItems, y + (height - 26) / 2);
    }
'@
} else {
$anchor = '        g_islandOverlayWidth = overlayWidth; g_islandOverlayHeight = overlayHeight;'
$sourceText = Insert-Once $sourceText $anchor @'
        if (ChargeStripVisible()) {
            controls::Canvas::SetLeft(chargeStripItems, localX + g_playerGrid.Width() + 11);
            controls::Canvas::SetTop(chargeStripItems, localY + (height - 26) / 2);
            overlayWidth += chargeStripWidth;
        }
        g_islandOverlayWidth = overlayWidth; g_islandOverlayHeight = overlayHeight;
'@
}
$anchor = if ($version -eq '1.0.15') { '    placement.Children().Append(island);' } else { '        placement.Children().Append(island);' }
$addition = @'
        if (!IsVerticalTaskbar()) {
            chargeStripItems = MakeChargeStripReadings();
            chargeStripItems.Height(26);
            chargeStripItems.Width(chargeStripWidth - 11);
            placement.Children().Append(chargeStripItems);
        }
'@
$sourceText = Insert-Once $sourceText $anchor "$anchor`n$addition"
$anchor = '    g_islandPlacementHost = nullptr;'
$sourceText = Insert-Once $sourceText "$anchor`n    g_islandBasePositionValid = false;" "$anchor`n    chargeStripItems = nullptr;`n    g_islandBasePositionValid = false;"
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
[IO.File]::WriteAllText($outputPath, $sourceText, [Text.UTF8Encoding]::new($false))
