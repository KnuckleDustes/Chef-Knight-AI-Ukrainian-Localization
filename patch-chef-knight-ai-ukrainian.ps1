param(
    [string]$GamePath,
    [string]$OutputPath,
    [switch]$Install,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$TranslationPath = Join-Path $ScriptRoot 'translation-uk.json'
$ToolsDir = Join-Path $ScriptRoot 'tools'
$CecilDll = Join-Path $ToolsDir 'Mono.Cecil.dll'

function Find-ChefKnightPath {
    if ($GamePath) {
        return $GamePath
    }

    $candidates = @(
        'D:\Steam\steamapps\common\Chef Knight',
        'C:\Program Files (x86)\Steam\steamapps\common\Chef Knight',
        'C:\Program Files\Steam\steamapps\common\Chef Knight',
        'E:\Steam\steamapps\common\Chef Knight'
    )

    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath (Join-Path $candidate 'Chef Knight.exe')) {
            return $candidate
        }
    }

    throw 'Chef Knight was not found automatically. Pass -GamePath "X:\Steam\steamapps\common\Chef Knight".'
}

function Ensure-MonoCecil {
    if (Test-Path -LiteralPath $CecilDll) {
        return
    }

    New-Item -ItemType Directory -Path $ToolsDir -Force | Out-Null

    $version = '0.11.6'
    $packageUrl = "https://www.nuget.org/api/v2/package/Mono.Cecil/$version"
    $packagePath = Join-Path $ToolsDir "Mono.Cecil.$version.nupkg"
    $extractPath = Join-Path $ToolsDir "Mono.Cecil.$version"

    Write-Host "Downloading Mono.Cecil $version from NuGet..."
    $client = New-Object System.Net.WebClient
    $client.DownloadFile($packageUrl, $packagePath)

    if (Test-Path -LiteralPath $extractPath) {
        Remove-Item -LiteralPath $extractPath -Recurse -Force
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($packagePath, $extractPath)

    $found = Get-ChildItem -LiteralPath $extractPath -Recurse -Filter 'Mono.Cecil.dll' |
        Where-Object { $_.FullName -match '\\lib\\net40\\' } |
        Select-Object -First 1

    if (-not $found) {
        $found = Get-ChildItem -LiteralPath $extractPath -Recurse -Filter 'Mono.Cecil.dll' | Select-Object -First 1
    }

    if (-not $found) {
        throw 'Could not find Mono.Cecil.dll inside the downloaded NuGet package.'
    }

    Copy-Item -LiteralPath $found.FullName -Destination $CecilDll -Force
}

function Test-AlreadyPatched {
    param([string]$AssemblyPath)

    $asm = [Mono.Cecil.AssemblyDefinition]::ReadAssembly($AssemblyPath)
    try {
        return [bool]($asm.MainModule.Types | Where-Object FullName -eq 'ChefKnightUkrainian.Translator')
    }
    finally {
        $asm.Dispose()
    }
}

function Build-PatchedLocalizationDll {
    param(
        [string]$SourceDll,
        [string]$DestinationDll,
        [string]$ManagedDir
    )

    $translationJson = [IO.File]::ReadAllText($TranslationPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
    $translations = [ordered]@{}

    foreach ($table in $translationJson) {
        foreach ($entry in $table.entries) {
            if ([string]::IsNullOrEmpty($entry.source)) { continue }
            if (-not $translations.Contains($entry.source)) {
                $translations[$entry.source] = [string]$entry.translation
            }
        }
    }

    $tmpIn = Join-Path $env:TEMP 'ChefKnight.Unity.Localization.input.dll'
    $tmpOut = Join-Path $env:TEMP 'ChefKnight.Unity.Localization.uk.output.dll'
    Copy-Item -LiteralPath $SourceDll -Destination $tmpIn -Force
    if (Test-Path -LiteralPath $tmpOut) {
        Remove-Item -LiteralPath $tmpOut -Force
    }

    $resolver = New-Object Mono.Cecil.DefaultAssemblyResolver
    $resolver.AddSearchDirectory($ManagedDir)

    $readerParams = New-Object Mono.Cecil.ReaderParameters
    $readerParams.ReadingMode = [Mono.Cecil.ReadingMode]::Immediate
    $readerParams.AssemblyResolver = $resolver

    $asm = [Mono.Cecil.AssemblyDefinition]::ReadAssembly($tmpIn, $readerParams)
    $module = $asm.MainModule

    $typeAttrs = [Mono.Cecil.TypeAttributes](
        [int][Mono.Cecil.TypeAttributes]::Public -bor
        [int][Mono.Cecil.TypeAttributes]::Abstract -bor
        [int][Mono.Cecil.TypeAttributes]::Sealed -bor
        [int][Mono.Cecil.TypeAttributes]::BeforeFieldInit
    )
    $translator = New-Object Mono.Cecil.TypeDefinition(
        'ChefKnightUkrainian',
        'Translator',
        $typeAttrs,
        $module.TypeSystem.Object
    )
    $module.Types.Add($translator)

    $methodAttrs = [Mono.Cecil.MethodAttributes](
        [int][Mono.Cecil.MethodAttributes]::Public -bor
        [int][Mono.Cecil.MethodAttributes]::Static -bor
        [int][Mono.Cecil.MethodAttributes]::HideBySig
    )
    $translate = New-Object Mono.Cecil.MethodDefinition('Translate', $methodAttrs, $module.TypeSystem.String)
    $translate.Parameters.Add((New-Object Mono.Cecil.ParameterDefinition(
        'value',
        [Mono.Cecil.ParameterAttributes]::None,
        $module.TypeSystem.String
    ))) | Out-Null
    $translator.Methods.Add($translate)

    $stringEquals = New-Object Mono.Cecil.MethodReference(
        'op_Equality',
        $module.TypeSystem.Boolean,
        $module.TypeSystem.String
    )
    $stringEquals.HasThis = $false
    $stringEquals.Parameters.Add((New-Object Mono.Cecil.ParameterDefinition($module.TypeSystem.String))) | Out-Null
    $stringEquals.Parameters.Add((New-Object Mono.Cecil.ParameterDefinition($module.TypeSystem.String))) | Out-Null

    $il = $translate.Body.GetILProcessor()
    $firstCheck = $il.Create([Mono.Cecil.Cil.OpCodes]::Ldarg_0)
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ldarg_0))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Brtrue, $firstCheck))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ldnull))
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ret))
    $il.Append($firstCheck)

    foreach ($key in $translations.Keys) {
        $next = $il.Create([Mono.Cecil.Cil.OpCodes]::Ldarg_0)
        $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ldstr, [string]$key))
        $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Call, $stringEquals))
        $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Brfalse, $next))
        $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ldstr, [string]$translations[$key]))
        $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ret))
        $il.Append($next)
    }
    $il.Append($il.Create([Mono.Cecil.Cil.OpCodes]::Ret))

    $tableEntryData = $module.Types | Where-Object FullName -eq 'UnityEngine.Localization.Tables.TableEntryData'
    if (-not $tableEntryData) {
        throw 'Could not find UnityEngine.Localization.Tables.TableEntryData in Unity.Localization.dll.'
    }

    $getLocalized = $tableEntryData.Methods | Where-Object Name -eq 'get_Localized'
    if (-not $getLocalized) {
        throw 'Could not find TableEntryData.get_Localized in Unity.Localization.dll.'
    }

    $getIl = $getLocalized.Body.GetILProcessor()
    $inserted = 0
    foreach ($instruction in $getLocalized.Body.Instructions) {
        if ($instruction.OpCode -eq [Mono.Cecil.Cil.OpCodes]::Ret) {
            $getIl.InsertBefore($instruction, $getIl.Create([Mono.Cecil.Cil.OpCodes]::Call, $translate))
            $inserted++
            break
        }
    }

    if ($inserted -ne 1) {
        throw 'Could not patch TableEntryData.get_Localized.'
    }

    $asm.Write($tmpOut)
    $asm.Dispose()

    New-Item -ItemType Directory -Path (Split-Path -Parent $DestinationDll) -Force | Out-Null
    Copy-Item -LiteralPath $tmpOut -Destination $DestinationDll -Force

    return [pscustomobject]@{
        TranslationCount = $translations.Count
        Output = $DestinationDll
    }
}

if (-not (Test-Path -LiteralPath $TranslationPath)) {
    throw "Missing translation file: $TranslationPath"
}

Ensure-MonoCecil
[Reflection.Assembly]::Load([IO.File]::ReadAllBytes($CecilDll)) | Out-Null

$resolvedGamePath = Find-ChefKnightPath
$managedDir = Join-Path $resolvedGamePath 'Chef Knight_Data\Managed'
$sourceDll = Join-Path $managedDir 'Unity.Localization.dll'

if (-not (Test-Path -LiteralPath $sourceDll)) {
    throw "Could not find Unity.Localization.dll at: $sourceDll"
}

if ((Test-AlreadyPatched $sourceDll) -and -not $Force) {
    throw 'The installed Unity.Localization.dll already looks patched. Restore the original file via Steam integrity check, or run with -Force.'
}

if (-not $OutputPath) {
    $OutputPath = Join-Path $ScriptRoot 'dist\Chef Knight Ukrainian AI Translation Patch'
}

$patchDll = Join-Path $OutputPath 'Chef Knight_Data\Managed\Unity.Localization.dll'
$result = Build-PatchedLocalizationDll -SourceDll $sourceDll -DestinationDll $patchDll -ManagedDir $managedDir

Write-Host "Created patch file:"
Write-Host "  $($result.Output)"
Write-Host "Translations embedded: $($result.TranslationCount)"

if ($Install) {
    $backupPath = Join-Path $managedDir 'Unity.Localization.dll.uk-ai-backup'
    if (-not (Test-Path -LiteralPath $backupPath)) {
        Copy-Item -LiteralPath $sourceDll -Destination $backupPath -Force
        Write-Host "Backup created:"
        Write-Host "  $backupPath"
    }
    else {
        Write-Host "Backup already exists:"
        Write-Host "  $backupPath"
    }

    Copy-Item -LiteralPath $patchDll -Destination $sourceDll -Force
    Write-Host "Installed Ukrainian AI-generated localization."
}
else {
    Write-Host ''
    Write-Host 'Install manually by copying the contents of this folder into the game folder:'
    Write-Host "  $OutputPath"
}

if (Test-Path -LiteralPath $ToolsDir) {
    Remove-Item -LiteralPath $ToolsDir -Recurse -Force
    Write-Host ''
    Write-Host 'Temporary tools folder removed.'
}
