param(
    [string]$Url = "http://localhost/nori_v3/menu.php",
    [string]$Out = "before.csv"
)

$results = @(1..30 | ForEach-Object {
    $i = $_
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    $status = 0

    try {
        $response = Invoke-WebRequest -Uri $Url `
            -UseBasicParsing -TimeoutSec 30
        $status = [int]$response.StatusCode
    }
    catch {
        if ($_.Exception.Response) {
            $status = [int]$_.Exception.Response.StatusCode
        }
    }

    $timer.Stop()
    $ms = [math]::Round($timer.Elapsed.TotalMilliseconds, 2)

    Write-Host "Request $i : $status - $ms ms"

    [PSCustomObject]@{
        Request = $i
        Status = $status
        Time_ms = $ms
    }
})

$results | Export-Csv $Out -NoTypeInformation -Encoding UTF8

$sorted = @($results.Time_ms | Sort-Object)
$median = ($sorted[14] + $sorted[15]) / 2
$p95 = $sorted[28]
$errors = @($results | Where-Object {
    $_.Status -ne 200
}).Count

Write-Host ""
Write-Host "Requests: 30"
Write-Host "Median: $median ms"
Write-Host "P95: $p95 ms"
Write-Host "Errors: $errors"
Write-Host "Saved: $Out"