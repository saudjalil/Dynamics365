$ErrorActionPreference = 'Stop'
$stopOrder = @('DynamicsAxBatch', 'W3SVC', 'SQLServerReportingServices', 'SQLSERVERAGENT', 'MSSQLSERVER')
$startOrder = @('MSSQLSERVER', 'SQLSERVERAGENT', 'SQLServerReportingServices', 'W3SVC', 'DynamicsAxBatch')
try {
    # Validate all names before changing any service.
    foreach ($name in $stopOrder) { $null = Get-Service -Name $name -ErrorAction Stop }
    foreach ($name in $stopOrder) {
        Write-Host "Stopping $name..."
        $service = Get-Service -Name $name
        Stop-Service -InputObject $service -ErrorAction Stop
        $service.WaitForStatus('Stopped', [TimeSpan]::FromSeconds(120))
    }
    foreach ($name in $startOrder) {
        Write-Host "Starting $name..."
        $service = Get-Service -Name $name
        Start-Service -InputObject $service -ErrorAction Stop
        $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(120))
    }
    Write-Host 'All five services are running.' -ForegroundColor Green
    Get-Service -Name $startOrder | Format-Table Name, Status -AutoSize
} catch {
    Write-Host "Failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host 'Attempting to bring all five services back online...'
    foreach ($name in $startOrder) {
        try {
            $service = Get-Service -Name $name -ErrorAction Stop
            Start-Service -InputObject $service -ErrorAction Stop
            $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(120))
        } catch { Write-Host "Could not start ${name}: $($_.Exception.Message)" -ForegroundColor Red }
    }
    Read-Host 'Press Enter to close'
    exit 1
}
Read-Host 'Press Enter to close'
