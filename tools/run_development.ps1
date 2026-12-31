param(
    [string] $Device = 'chrome',
    [string] $EmulatorHost = ''
)

$ErrorActionPreference = 'Stop'
$projectId = 'demo-bus-route-helper'
$authPort = 19099
$firestorePort = 18080
$hubPort = 14400
$apiPort = 18000
$repoRoot = Split-Path -Parent $PSScriptRoot
$startedProcesses = [System.Collections.Generic.List[int]]::new()
$logDirectory = Join-Path $env:TEMP 'bus-route-helper-dev'
New-Item -ItemType Directory -Force -Path $logDirectory | Out-Null

function Test-TcpPort([int] $Port) {
    $client = [System.Net.Sockets.TcpClient]::new()
    try {
        $task = $client.ConnectAsync('127.0.0.1', $Port)
        return $task.Wait(700) -and $client.Connected
    } catch {
        return $false
    } finally {
        $client.Dispose()
    }
}

function Wait-Until([scriptblock] $Check, [string] $What, [int] $Seconds = 90) {
    $end = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $end) {
        try { if (& $Check) { return } } catch { }
        Start-Sleep -Seconds 1
    }
    throw "Timed out waiting for $What. Check logs in $logDirectory."
}

function Test-FirebaseEmulators {
    if (-not (Test-TcpPort $hubPort)) { return $false }
    try {
        $emulators = Invoke-RestMethod "http://127.0.0.1:$hubPort/emulators" -TimeoutSec 2
        return ($null -ne $emulators.auth) -and ($null -ne $emulators.firestore)
    } catch {
        return $false
    }
}

function Test-LocalApi {
    try {
        $routes = Invoke-RestMethod "http://127.0.0.1:$apiPort/routes" -TimeoutSec 3
        $stops = Invoke-RestMethod "http://127.0.0.1:$apiPort/stops" -TimeoutSec 3
        return ($routes.items.Count -eq 16) -and ($stops.items.Count -eq 52)
    } catch {
        return $false
    }
}

function Start-Child([string] $File, [string[]] $Arguments, [string] $Name, [string] $WorkingDirectory = $repoRoot) {
    $stdout = Join-Path $logDirectory "$Name.out.log"
    $stderr = Join-Path $logDirectory "$Name.err.log"
    $process = Start-Process -FilePath $File -ArgumentList $Arguments -WorkingDirectory $WorkingDirectory `
        -WindowStyle Hidden -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
    $startedProcesses.Add($process.Id)
    return $process
}

try {
    $flutter = Get-Command flutter.bat -ErrorAction SilentlyContinue
    if (-not $flutter) { throw 'Flutter is not on PATH. Add the Flutter SDK bin directory, then rerun.' }
    $python = Join-Path $repoRoot 'backend/.venv/Scripts/python.exe'
    if (-not (Test-Path $python)) {
        throw 'The backend virtual environment is missing. Create it and install backend/requirements-lock.txt as described in DEPLOYMENT.md.'
    }
    $java = Get-Command java.exe -ErrorAction SilentlyContinue
    if (-not $java) {
        throw 'JDK 25 or newer is required by the Firestore emulator. Install a supported JDK and put java.exe on PATH.'
    }
    $javaVersionOutput = (& $java.Source -version 2>&1 | Out-String)
    $javaVersion = [regex]::Match($javaVersionOutput, '(?m)version "(?<major>\d+)')
    if (-not $javaVersion.Success -or [int]$javaVersion.Groups['major'].Value -lt 25) {
        throw 'JDK 25 or newer is required by the Firebase CLI 16.0.1 Firestore emulator. Select a supported JDK and put java.exe on PATH.'
    }

    $firebase = Get-Command firebase.cmd -ErrorAction SilentlyContinue
    if (-not $firebase) {
        $globalFirebasePath = Join-Path $env:APPDATA 'npm/firebase.cmd'
        if (Test-Path $globalFirebasePath) {
            $firebase = [pscustomobject]@{ Source = $globalFirebasePath }
        }
    }
    $npx = Get-Command npx.cmd -ErrorAction SilentlyContinue
    if (-not $firebase -and -not $npx) {
        throw 'Firebase CLI is missing. Install Node.js and run npm install --global firebase-tools@16.0.1, then rerun.'
    }

    $hubBusy = Test-TcpPort $hubPort
    $loggingBusy = Test-TcpPort 14500
    $emulatorPortsBusy = (Test-TcpPort $authPort) -or (Test-TcpPort $firestorePort)
    if ($hubBusy -or $loggingBusy -or $emulatorPortsBusy) {
        if (-not (Test-FirebaseEmulators)) {
            throw "Firebase emulator ports conflict with another process. Expected project $projectId with Auth:$authPort, Firestore:$firestorePort and hub:$hubPort. Stop the conflicting service and rerun; no process was terminated."
        }
        Write-Host 'Reusing the running Auth and Firestore emulators.'
    } else {
        if ($firebase) {
            $process = Start-Child $firebase.Source @('emulators:start', '--project', $projectId, '--only', 'auth,firestore', '--config', (Join-Path $repoRoot 'firebase.json')) 'firebase' $logDirectory
        } else {
            $process = Start-Child $npx.Source @('--yes', '--package=firebase-tools@16.0.1', 'firebase', 'emulators:start', '--project', $projectId, '--only', 'auth,firestore', '--config', (Join-Path $repoRoot 'firebase.json')) 'firebase' $logDirectory
        }
        Wait-Until { Test-FirebaseEmulators } 'Auth and Firestore emulators'
        Write-Host "Started Firebase emulators for $projectId (Auth:$authPort, Firestore:$firestorePort)."
    }

    if (Test-TcpPort $apiPort) {
        if (-not (Test-LocalApi)) {
            throw "Port $apiPort is occupied by a service that did not return this project's expected 16 routes and 52 stops. No process was terminated."
        }
        Write-Host 'Reusing the verified local API (16 routes, 52 stops).'
    } else {
        $null = Start-Child $python @('-m', 'uvicorn', 'app.main:app', '--app-dir', 'backend', '--host', '127.0.0.1', '--port', "$apiPort") 'api'
        Wait-Until { Test-LocalApi } 'local API (16 routes, 52 stops)'
        Write-Host "Started local API at http://127.0.0.1:$apiPort."
    }

    Write-Host 'Starting Flutter development app. Press Ctrl+C to stop it and the services started by this launcher.'
    if (-not $EmulatorHost) {
        if ($env:EMULATOR_HOST) {
            $EmulatorHost = $env:EMULATOR_HOST
        } elseif ($Device -eq 'chrome') {
            $EmulatorHost = '127.0.0.1'
        } else {
            $EmulatorHost = '10.0.2.2'
        }
    }
    & $flutter.Source run -d $Device --dart-define=APP_ENV=development --dart-define=EMULATOR_HOST=$EmulatorHost
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    foreach ($processId in $startedProcesses) {
        # Only terminate process trees started above; reused services are untouched.
        & taskkill.exe /PID $processId /T /F 2>$null | Out-Null
    }
}
