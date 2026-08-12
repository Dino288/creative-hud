# Builds creativehud-1.0.0.jar from source.
# Usage: .\build.ps1 [-Instance "C:\...\Create But Mine"] [-Libraries "C:\...\Install\libraries"] [-Install]
param(
    [string]$Instance = "C:\Users\luke4\curseforge\minecraft\Instances\Create But Mine",
    [string]$Libraries = "C:\Users\luke4\curseforge\minecraft\Install\libraries",
    [switch]$Install
)

$ErrorActionPreference = "Continue"

function Find-Jdk21 {
    $candidates = @()
    if ($env:JAVA_HOME) { $candidates += $env:JAVA_HOME.TrimEnd("\") }
    $candidates += Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory -Filter "jdk-21*" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    $candidates += Get-ChildItem "C:\Program Files\Java" -Directory -Filter "jdk-21*" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    $candidates += Get-ChildItem "C:\Program Files\Microsoft" -Directory -Filter "jdk-21*" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    foreach ($c in $candidates) {
        $javac = Join-Path $c "bin\javac.exe"
        if (Test-Path $javac) {
            $ver = & $javac -version 2>&1
            if (($ver -join " ") -match "javac 21") { return $c }
        }
    }
    throw "JDK 21 not found. Install it or set JAVA_HOME to a JDK 21."
}

function Get-Jar([string]$Dir, [string]$Filter) {
    $jar = Get-ChildItem $Dir -Filter $Filter | Select-Object -First 1
    if (-not $jar) { throw "no jar matching '$Filter' found in $Dir" }
    return $jar.FullName
}

$JdkRoot = Find-Jdk21
$Javac = Join-Path $JdkRoot "bin\javac.exe"
$Jar = Join-Path $JdkRoot "bin\jar.exe"

if (-not (Test-Path $Libraries)) { throw "libraries folder not found: $Libraries" }
$Libraries = (Resolve-Path $Libraries).Path

$Client = Get-Jar (Join-Path $Libraries "net\minecraft\client\1.21.1-20240808.144430") "*-srg.jar"
$NeoForge = Get-Jar (Join-Path $Libraries "net\neoforged\neoforge\21.1.248") "*-universal.jar"
$Loader = Get-Jar (Join-Path $Libraries "net\neoforged\fancymodloader\loader\4.0.43") "*.jar"
$Bus = Get-Jar (Join-Path $Libraries "net\neoforged\bus\8.0.5") "*.jar"
$NightConfig = Get-Jar (Join-Path $Libraries "com\electronwill\night-config\core\3.8.3") "*.jar"

$Classpath = @($Client, $NeoForge, $Loader, $Bus, $NightConfig) -join ";"

$Src = Join-Path $PSScriptRoot "src"
$Out = Join-Path $PSScriptRoot "build\classes"
$Dist = Join-Path $PSScriptRoot "dist"
$Meta = Join-Path $PSScriptRoot "META-INF"
$Stage = Join-Path $PSScriptRoot "build\package"

New-Item -ItemType Directory -Path $Out -Force | Out-Null
New-Item -ItemType Directory -Path $Dist -Force | Out-Null

$Sources = Get-ChildItem -Recurse -Filter "*.java" $Src | ForEach-Object { $_.FullName }
& $Javac -cp $Classpath -d $Out $Sources
if ($LASTEXITCODE -ne 0) { throw "compilation failed" }

if (Test-Path $Stage) { Remove-Item -Recurse -Force $Stage }
New-Item -ItemType Directory -Path (Join-Path $Stage "META-INF") -Force | Out-Null
Copy-Item -Recurse -Force (Join-Path $Out "dev") (Join-Path $Stage "dev")
Copy-Item -Force (Join-Path $Meta "neoforge.mods.toml") (Join-Path $Stage "META-INF\neoforge.mods.toml")

$JarFile = Join-Path $Dist "creativehud-1.0.0.jar"
Remove-Item $JarFile -ErrorAction SilentlyContinue
& $Jar cf $JarFile -C $Stage .
if ($LASTEXITCODE -ne 0) { throw "jar packaging failed" }

Write-Host "Built $JarFile"

if ($Install) {
    $Mods = Join-Path $Instance "mods"
    Copy-Item -Force $JarFile $Mods
    Write-Host "Installed to $Mods"
}
