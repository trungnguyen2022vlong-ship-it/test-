param(
    [string]$WorkbookPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "Bao_Cao_Test_BlazeDemo.xlsx"),
    [string]$CucumberJsonPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "target\cucumber.json")
)

$ErrorActionPreference = "Stop"

function Get-StepStatus {
    param($Element)

    $statuses = @($Element.steps | ForEach-Object { $_.result.status })
    if ($statuses -contains "failed") { return "FAIL" }
    if ($statuses -contains "undefined") { return "UNDEFINED" }
    if ($statuses -contains "pending") { return "PENDING" }
    if ($statuses -contains "skipped") { return "SKIPPED" }
    if ($statuses.Count -gt 0 -and ($statuses | Where-Object { $_ -ne "passed" }).Count -eq 0) { return "PASS" }
    return "UNKNOWN"
}

function Get-ElementActualResult {
    param($Element)

    $failedStep = @($Element.steps | Where-Object { $_.result.status -eq "failed" } | Select-Object -First 1)
    if ($failedStep.Count -gt 0) {
        $message = [string]$failedStep[0].result.error_message
        if ([string]::IsNullOrWhiteSpace($message)) {
            $message = "Step failed without error message."
        }
        return "Failed at step: $($failedStep[0].name). $message"
    }

    $stepCount = @($Element.steps).Count
    return "$stepCount step(s) passed."
}

if (!(Test-Path -LiteralPath $WorkbookPath)) {
    throw "Workbook not found: $WorkbookPath"
}

if (!(Test-Path -LiteralPath $CucumberJsonPath)) {
    throw "Cucumber JSON not found: $CucumberJsonPath"
}

$features = Get-Content -Raw -LiteralPath $CucumberJsonPath | ConvertFrom-Json
$scenariosByLine = @{}
$backgroundStatuses = @()

foreach ($feature in $features) {
    foreach ($element in $feature.elements) {
        $status = Get-StepStatus $element
        if ($element.type -eq "background") {
            $backgroundStatuses += $status
        } elseif ($element.type -eq "scenario") {
            $scenariosByLine[[int]$element.line] = [pscustomobject]@{
                Status = $status
                Actual = Get-ElementActualResult $element
                Name = $element.name
            }
        }
    }
}

$backgroundStatus = if ($backgroundStatuses -contains "FAIL") { "FAIL" } elseif ($backgroundStatuses.Count -gt 0) { "PASS" } else { "NOT RUN" }
$backgroundActual = if ($backgroundStatus -eq "PASS") { "BlazeDemo background opened successfully before executed scenarios." } else { "Background failed or was not executed." }

$caseMapping = @{
    "BLZ_GUI_001" = @{ Lines = @(); Status = $backgroundStatus; Actual = $backgroundActual }
    "BLZ_GUI_002" = @{ Lines = @(13) }
    "BLZ_GUI_003" = @{ Lines = @(14) }
    "BLZ_GUI_004" = @{ Lines = @(25) }
    "BLZ_GUI_005" = @{ Lines = @(25) }
    "BLZ_GUI_006" = @{ Lines = @(38) }
    "BLZ_GUI_007" = @{ Lines = @(41) }
    "BLZ_GUI_008" = @{ Lines = @(38, 41) }
    "BLZ_GUI_009" = @{ Lines = @(25) }
    "BLZ_GUI_010" = @{ Lines = @(); Status = "NOT RUN"; Actual = "Dry-run regression case is not executed by run_blazedemo_auto.bat." }
}

function Resolve-CaseResult {
    param($Mapping)

    if ($Mapping.ContainsKey("Status")) {
        return [pscustomobject]@{ Status = $Mapping.Status; Actual = $Mapping.Actual }
    }

    $results = @()
    foreach ($line in $Mapping.Lines) {
        if ($scenariosByLine.ContainsKey($line)) {
            $results += $scenariosByLine[$line]
        }
    }

    if ($results.Count -eq 0) {
        return [pscustomobject]@{ Status = "NOT RUN"; Actual = "No executed Cucumber scenario was mapped to this test case." }
    }

    if (@($results | Where-Object { $_.Status -eq "FAIL" }).Count -gt 0) {
        $actual = (@($results | Where-Object { $_.Status -eq "FAIL" } | ForEach-Object { $_.Actual }) -join "`n")
        return [pscustomobject]@{ Status = "FAIL"; Actual = $actual }
    }

    if (@($results | Where-Object { $_.Status -ne "PASS" }).Count -gt 0) {
        $actual = ($results | ForEach-Object { "$($_.Name): $($_.Status)" }) -join "`n"
        return [pscustomobject]@{ Status = "INCONCLUSIVE"; Actual = $actual }
    }

    $actualPassed = ($results | ForEach-Object { "$($_.Name): $($_.Actual)" }) -join "`n"
    return [pscustomobject]@{ Status = "PASS"; Actual = $actualPassed }
}

function Ensure-Headers {
    param($Sheet, [string[]]$Headers)

    $headerMap = @{}
    $usedCols = $Sheet.UsedRange.Columns.Count
    for ($col = 1; $col -le $usedCols; $col++) {
        $text = [string]$Sheet.Cells.Item(1, $col).Text
        if (![string]::IsNullOrWhiteSpace($text)) {
            $headerMap[$text] = $col
        }
    }

    foreach ($header in $Headers) {
        if (!$headerMap.ContainsKey($header)) {
            $usedCols++
            $Sheet.Cells.Item(1, $usedCols).Value2 = $header
            $headerMap[$header] = $usedCols
        }
    }

    return $headerMap
}

function Upsert-AutoBug {
    param(
        $Sheet,
        [string]$TestCaseId,
        [string]$Actual,
        [string]$Evidence,
        [string]$LastRunTime
    )

    $headers = Ensure-Headers $Sheet @(
        "Bug ID", "Bug Title", "Severity", "Priority", "Environment", "Preconditions",
        "Steps to Reproduce", "Expected Result", "Actual Result", "Evidence",
        "Possible Cause", "Recommendation", "Status"
    )

    $bugId = "AUTO_$TestCaseId"
    $usedRows = [Math]::Max($Sheet.UsedRange.Rows.Count, 1)
    $targetRow = 0
    for ($row = 2; $row -le $usedRows; $row++) {
        if ([string]$Sheet.Cells.Item($row, $headers["Bug ID"]).Text -eq $bugId) {
            $targetRow = $row
            break
        }
    }
    if ($targetRow -eq 0) {
        $targetRow = $usedRows + 1
    }

    $Sheet.Cells.Item($targetRow, $headers["Bug ID"]).Value2 = $bugId
    $Sheet.Cells.Item($targetRow, $headers["Bug Title"]).Value2 = "[Auto] Test case $TestCaseId failed"
    $Sheet.Cells.Item($targetRow, $headers["Severity"]).Value2 = "Medium"
    $Sheet.Cells.Item($targetRow, $headers["Priority"]).Value2 = "P2"
    $Sheet.Cells.Item($targetRow, $headers["Environment"]).Value2 = "BlazeDemo"
    $Sheet.Cells.Item($targetRow, $headers["Steps to Reproduce"]).Value2 = "Run mapped automation test case $TestCaseId."
    $Sheet.Cells.Item($targetRow, $headers["Expected Result"]).Value2 = "Automation scenario passes."
    $Sheet.Cells.Item($targetRow, $headers["Actual Result"]).Value2 = $Actual
    $Sheet.Cells.Item($targetRow, $headers["Evidence"]).Value2 = "$Evidence; Last run: $LastRunTime"
    $Sheet.Cells.Item($targetRow, $headers["Recommendation"]).Value2 = "Review Cucumber report and screenshot evidence, then verify whether this is a product bug, data issue, or automation issue."
    $Sheet.Cells.Item($targetRow, $headers["Status"]).Value2 = "New"
}

$excel = New-Object -ComObject Excel.Application
$excel.DisplayAlerts = $false
$excel.Visible = $false
$workbook = $null

try {
    $workbook = $excel.Workbooks.Open((Resolve-Path -LiteralPath $WorkbookPath).Path)
    $sheet = $workbook.Worksheets.Item("Auto Test Cases")
    $bugsSheet = $workbook.Worksheets.Item("Bugs")

    $headerMap = Ensure-Headers $sheet @("Automation Status", "Actual Result", "Last Run Time", "Evidence")

    $lastRunTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $evidence = "target/cucumber/index.html; target/cucumber.json; target/screenshots"
    $usedRows = $sheet.UsedRange.Rows.Count

    for ($row = 2; $row -le $usedRows; $row++) {
        $testCaseId = [string]$sheet.Cells.Item($row, 1).Text
        if ($caseMapping.ContainsKey($testCaseId)) {
            $result = Resolve-CaseResult $caseMapping[$testCaseId]
            $sheet.Cells.Item($row, $headerMap["Automation Status"]).Value2 = $result.Status
            $sheet.Cells.Item($row, $headerMap["Actual Result"]).Value2 = $result.Actual
            $sheet.Cells.Item($row, $headerMap["Last Run Time"]).Value2 = $lastRunTime
            $sheet.Cells.Item($row, $headerMap["Evidence"]).Value2 = $evidence

            if ($result.Status -eq "FAIL") {
                Upsert-AutoBug $bugsSheet $testCaseId $result.Actual $evidence $lastRunTime
            }
        }
    }

    $sheet.Range($sheet.Cells.Item(1, 1), $sheet.Cells.Item(1, $sheet.UsedRange.Columns.Count)).Font.Bold = $true
    $sheet.Range($sheet.Cells.Item(1, 1), $sheet.Cells.Item($sheet.UsedRange.Rows.Count, $sheet.UsedRange.Columns.Count)).WrapText = $true
    $sheet.Columns.Item($headerMap["Automation Status"]).ColumnWidth = 20
    $sheet.Columns.Item($headerMap["Actual Result"]).ColumnWidth = 60
    $sheet.Columns.Item($headerMap["Last Run Time"]).ColumnWidth = 22
    $sheet.Columns.Item($headerMap["Evidence"]).ColumnWidth = 36

    $workbook.Save()
    Write-Output "Updated BlazeDemo Excel results: $WorkbookPath"
} finally {
    if ($workbook) {
        $workbook.Close($true) | Out-Null
        [System.Runtime.InteropServices.Marshal]::ReleaseComObject($workbook) | Out-Null
    }
    $excel.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel) | Out-Null
}
