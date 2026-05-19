$root = $PSScriptRoot
$swift = Get-ChildItem -Path "$root\Organaizer" -Filter *.swift -Recurse | ForEach-Object {
    $_.FullName.Substring("$root\".Length) -replace '\\','/'
}

function New-Id { return ([guid]::NewGuid().ToString("N").Substring(0,24)).ToUpper() }

$productRef = New-Id
$projectId = New-Id
$targetId = New-Id
$sourcesPhase = New-Id
$resourcesPhase = New-Id
$mainGroup = New-Id
$productsGroup = New-Id
$orgGroup = New-Id
$targetConfigList = New-Id
$projectConfigList = New-Id
$debugCfg = New-Id
$releaseCfg = New-Id
$tDebug = New-Id
$tRelease = New-Id
$infoRef = New-Id
$assetsRef = New-Id
$assetsBuild = New-Id

$fileRefs = @{}
$buildFiles = @{}
foreach ($f in $swift) {
    $fileRefs[$f] = New-Id
    $buildFiles[$f] = New-Id
}

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("// !$*UTF8*$!")
[void]$sb.AppendLine("{")
[void]$sb.AppendLine("`tarchiveVersion = 1;")
[void]$sb.AppendLine("`tclasses = {};")
[void]$sb.AppendLine("`tobjectVersion = 56;")
[void]$sb.AppendLine("`tobjects = {")

[void]$sb.AppendLine("`t`t$productRef /* Organaizer.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = Organaizer.app; sourceTree = BUILT_PRODUCTS_DIR; };")
[void]$sb.AppendLine("`t`t$infoRef /* Info.plist */ = {isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = `"<group>`"; };")
[void]$sb.AppendLine("`t`t$assetsRef /* Assets.xcassets */ = {isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = `"<group>`"; };")

foreach ($f in $swift) {
    $name = Split-Path $f -Leaf
    [void]$sb.AppendLine("`t`t$($fileRefs[$f]) /* $name */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = $name; sourceTree = `"<group>`"; };")
}

foreach ($f in $swift) {
    $name = Split-Path $f -Leaf
    [void]$sb.AppendLine("`t`t$($buildFiles[$f]) /* $name in Sources */ = {isa = PBXBuildFile; fileRef = $($fileRefs[$f]) /* $name */; };")
}
[void]$sb.AppendLine("`t`t$assetsBuild /* Assets in Resources */ = {isa = PBXBuildFile; fileRef = $assetsRef /* Assets.xcassets */; };")

[void]$sb.AppendLine("`t`t$sourcesPhase /* Sources */ = {isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = (")
foreach ($f in $swift) {
    $name = Split-Path $f -Leaf
    [void]$sb.AppendLine("`t`t`t$($buildFiles[$f]) /* $name in Sources */,")
}
[void]$sb.AppendLine("`t`t); runOnlyForDeploymentPostprocessing = 0; };")

[void]$sb.AppendLine("`t`t$resourcesPhase /* Resources */ = {isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = ($assetsBuild /* Assets */); runOnlyForDeploymentPostprocessing = 0; };")

[void]$sb.AppendLine("`t`t$targetId /* Organaizer */ = {isa = PBXNativeTarget; buildConfigurationList = $targetConfigList; buildPhases = ($sourcesPhase, $resourcesPhase); buildRules = (); dependencies = (); name = Organaizer; productName = Organaizer; productReference = $productRef; productType = `"com.apple.product-type.application`"; };")

[void]$sb.AppendLine("`t`t$projectId /* Project */ = {isa = PBXProject; attributes = {LastSwiftUpdateCheck = 1500; LastUpgradeCheck = 1500;}; buildConfigurationList = $projectConfigList; compatibilityVersion = `"Xcode 14.0`"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base); mainGroup = $mainGroup; productRefGroup = $productsGroup; projectDirPath = `"`"; projectRoot = `"`"; targets = ($targetId); };")

# Groups by folder
$folders = @{}
foreach ($f in $swift) {
    $dir = Split-Path $f -Parent
    if (-not $dir) { $dir = "." }
    if (-not $folders.ContainsKey($dir)) { $folders[$dir] = New-Id }
}
$themeGroup = New-Id; $modelsGroup = New-Id; $utilsGroup = New-Id; $servicesGroup = New-Id; $vmGroup = New-Id; $viewsGroup = New-Id

function Write-Group($id, $name, $path, $children) {
    [void]$sb.AppendLine("`t`t$id /* $name */ = {isa = PBXGroup; children = ($children); path = $path; sourceTree = `"<group>`"; };")
}

$themeChildren = ($swift | Where-Object { $_ -like 'Organaizer/Theme/*' } | ForEach-Object { $fileRefs[$_] }) -join ', '
$modelsChildren = ($swift | Where-Object { $_ -like 'Organaizer/Models/*' } | ForEach-Object { $fileRefs[$_] }) -join ', '
$utilsChildren = ($swift | Where-Object { $_ -like 'Organaizer/Utils/*' } | ForEach-Object { $fileRefs[$_] }) -join ', '
$servicesChildren = ($swift | Where-Object { $_ -like 'Organaizer/Services/*' } | ForEach-Object { $fileRefs[$_] }) -join ', '
$vmChildren = ($swift | Where-Object { $_ -like 'Organaizer/ViewModels/*' } | ForEach-Object { $fileRefs[$_] }) -join ', '
$viewsChildren = ($swift | Where-Object { $_ -like 'Organaizer/Views/*' } | ForEach-Object { $fileRefs[$_] }) -join ', '
$rootSwift = ($swift | Where-Object { $_ -match '^Organaizer/[^/]+\.swift$' } | ForEach-Object { $fileRefs[$_] }) -join ', '

Write-Group $themeGroup Theme Theme $themeChildren
Write-Group $modelsGroup Models Models $modelsChildren
Write-Group $utilsGroup Utils Utils $utilsChildren
Write-Group $servicesGroup Services Services $servicesChildren
Write-Group $vmGroup ViewModels ViewModels $vmChildren
Write-Group $viewsGroup Views Views $viewsChildren

[void]$sb.AppendLine("`t`t$orgGroup /* Organaizer */ = {isa = PBXGroup; children = ($rootSwift, $themeGroup, $modelsGroup, $utilsGroup, $servicesGroup, $vmGroup, $viewsGroup, $infoRef, $assetsRef); path = Organaizer; sourceTree = `"<group>`"; };")
[void]$sb.AppendLine("`t`t$productsGroup /* Products */ = {isa = PBXGroup; children = ($productRef); name = Products; sourceTree = `"<group>`"; };")
[void]$sb.AppendLine("`t`t$mainGroup = {isa = PBXGroup; children = ($orgGroup, $productsGroup); sourceTree = `"<group>`"; };")

foreach ($pair in @(
    @($debugCfg,'Debug','YES'),
    @($releaseCfg,'Release','NO')
)) {
    $id,$name,$dbg = $pair
    [void]$sb.AppendLine("`t`t$id = {isa = XCBuildConfiguration; buildSettings = {IPHONEOS_DEPLOYMENT_TARGET = 17.0; SDKROOT = iphoneos; SWIFT_VERSION = 5.0; DEBUG_INFORMATION_FORMAT = dwarf;}; name = $name; };")
}

foreach ($pair in @(@($tDebug,'Debug'),@($tRelease,'Release'))) {
    $id,$name = $pair
    [void]$sb.AppendLine("`t`t$id = {isa = XCBuildConfiguration; buildSettings = {ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon; CODE_SIGN_STYLE = Automatic; CURRENT_PROJECT_VERSION = 8; GENERATE_INFOPLIST_FILE = YES; INFOPLIST_FILE = Organaizer/Info.plist; INFOPLIST_KEY_CFBundleDisplayName = Organaizer; INFOPLIST_KEY_NSUserNotificationsUsageDescription = `"Reminders for tasks and events`"; INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES; INFOPLIST_KEY_UILaunchScreen_Generation = YES; MARKETING_VERSION = 2.6; PRODUCT_BUNDLE_IDENTIFIER = com.organaizer.app; PRODUCT_NAME = `"`$(TARGET_NAME)`"; SWIFT_EMIT_LOC_STRINGS = YES; TARGETED_DEVICE_FAMILY = `"1,2`";}; name = $name; };")
}

[void]$sb.AppendLine("`t`t$projectConfigList = {isa = XCConfigurationList; buildConfigurations = ($debugCfg, $releaseCfg); defaultConfigurationName = Release;};")
[void]$sb.AppendLine("`t`t$targetConfigList = {isa = XCConfigurationList; buildConfigurations = ($tDebug, $tRelease); defaultConfigurationName = Release;};")
[void]$sb.AppendLine("`t};")
[void]$sb.AppendLine("`trootObject = $projectId /* Project */;")
[void]$sb.AppendLine("}")

$projDir = Join-Path $root "Organaizer.xcodeproj"
New-Item -ItemType Directory -Force -Path $projDir | Out-Null
$sb.ToString() | Set-Content -Path (Join-Path $projDir "project.pbxproj") -Encoding UTF8
$ws = Join-Path $projDir "project.xcworkspace"
New-Item -ItemType Directory -Force -Path $ws | Out-Null
@'
<?xml version="1.0" encoding="UTF-8"?>
<Workspace version="1.0">
   <FileRef location="self:"></FileRef>
</Workspace>
'@ | Set-Content -Path (Join-Path $ws "contents.xcworkspacedata") -Encoding UTF8
Write-Host "Generated Organaizer.xcodeproj with $($swift.Count) Swift files"
