<#
.SYNOPSIS
PowerShell runner for standalone skill repository mob-maps-geolocation-geofencing.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mob-maps-geolocation-geofencing'
)

$ErrorActionPreference = 'Stop'
$SkillId = '095'
$SkillSlug = 'mob-maps-geolocation-geofencing'
$RepoUrl = 'https://github.com/vbc-official/mob-maps-geolocation-geofencing.git'

$RequiredInputs = @(
    @{ Field = 'Location Use Case'; Detail = 'One-shot lookup, active navigation, passive geofencing, or periodic fleet tracking.' },
    @{ Field = 'Accuracy & Latency'; Detail = 'Required accuracy (10m vs 100m vs 1km) and update cadence.' },
    @{ Field = 'Map SDK & Volume'; Detail = 'MapKit, Google Maps SDK, Mapbox, and max simultaneous marker count.' },
    @{ Field = 'Store Policy Constraints'; Detail = 'Background location justification required for App Store / Play Store review.' }
)
$Checklist = @(
    'Progressive location permission flow with background rationale UI.',
    'Accuracy-filtered, battery-safe location service and dynamic geofence manager.',
    'Clustered map view with debounced viewport loading.',
    'Field/simulator test results for route accuracy, geofence triggers, and battery usage.'
)

$WorkflowSteps = @(
    @{ Step = 'Design Progressive Permission Flow'; Actions = @('Request Approximate/When-In-Use location first at the moment of user intent.', 'Explain background value in a pre-prompt before requesting Always / ACCESS_BACKGROUND_LOCATION.') },
    @{ Step = 'Configure Battery-Safe Location Providers'; Actions = @('Use FusedLocationProviderClient (PRIORITY_BALANCED_POWER_ACCURACY) on Android and appropriate distanceFilter on iOS.', 'Stop location updates automatically when stationary or when tracking session ends.') },
    @{ Step = 'Implement OS-Managed Geofencing'; Actions = @('Register circular geofences within OS limits (20 regions on iOS, 100 on Android) with a >= 100-150m radius.', 'Handle geofence entry/exit events via BroadcastReceiver/WorkManager on Android and CLLocationManagerDelegate on iOS.') },
    @{ Step = 'Optimize Map Rendering and Marker Clustering'; Actions = @('Cluster dense markers on a background thread (Supercluster / MapKit clustering) before updating map annotations.', 'Throttle camera-move queries with debounce and viewport bounding-box filtering.') },
    @{ Step = 'Test with Simulated Routes and Stationary Drift'; Actions = @('Filter noisy GPS points by horizontalAccuracy threshold and impossible speed jumps.', 'Test background transitions, app termination recovery, and battery impact over 1-hour field runs.') }
)
$Rules = @(
    'OS geofence limits: max 20 monitored regions per app on iOS, max 100 on Android; use dynamic nearest-N rotation for larger sets.',
    'Minimum reliable geofence radius is >= 100-150 meters to avoid missed triggers due to cell/Wi-Fi triangulation.',
    'Discard GPS fixes with horizontalAccuracy > 50-100m for precision tracking.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Battery-Safe Background Geolocation, Maps Clustering, and Geofencing'
            Category = 'Mobile, Desktop & Extensions'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
