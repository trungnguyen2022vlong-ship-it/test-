param(
    [string]$WorkbookPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "Bao_Cao_Test_Hoc_Vien.xlsx"),
    [string]$CucumberJsonPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "target\cucumber.json")
)

$ErrorActionPreference = "Stop"

function Get-StepStatus {
    param($Element)

    $statuses = @()
    foreach ($step in @($Element.steps)) {
        if ($step.result -and $step.result.status) {
            $statuses += $step.result.status
        }
    }
    foreach ($hook in @($Element.before) + @($Element.after)) {
        if ($hook.result -and $hook.result.status) {
            $statuses += $hook.result.status
        }
    }

    if ($statuses -contains "failed") { return "FAIL" }
    if ($statuses -contains "undefined") { return "UNDEFINED" }
    if ($statuses -contains "pending") { return "PENDING" }
    if ($statuses -contains "skipped") { return "SKIPPED" }
    if ($statuses.Count -gt 0 -and @($statuses | Where-Object { $_ -ne "passed" }).Count -eq 0) { return "PASS" }
    return "UNKNOWN"
}

function Get-ElementActualResult {
    param($Element)

    foreach ($step in @($Element.steps)) {
        if ($step.result -and $step.result.status -eq "failed") {
            $message = [string]$step.result.error_message
            if ([string]::IsNullOrWhiteSpace($message)) {
                $message = "Step failed without error message."
            }
            return "Failed at step: $($step.name). $message"
        }
    }

    foreach ($hook in @($Element.before) + @($Element.after)) {
        if ($hook.result -and $hook.result.status -eq "failed") {
            $message = [string]$hook.result.error_message
            if ([string]::IsNullOrWhiteSpace($message)) {
                $message = "Hook failed without error message."
            }
            return "Failed in hook. $message"
        }
    }

    $stepCount = @($Element.steps).Count
    return "$stepCount step(s) passed."
}

function Resolve-CaseResult {
    param($Mapping, $ScenariosByLine)

    $results = @()
    foreach ($line in $Mapping.Lines) {
        if ($ScenariosByLine.ContainsKey($line)) {
            $results += $ScenariosByLine[$line]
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
        $actual = ($results | ForEach-Object { "$($_.Name): $($_.Status) - $($_.Actual)" }) -join "`n"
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
    $Sheet.Cells.Item($targetRow, $headers["Environment"]).Value2 = "YoEdu Management/API"
    $Sheet.Cells.Item($targetRow, $headers["Steps to Reproduce"]).Value2 = "Run mapped automation test case $TestCaseId."
    $Sheet.Cells.Item($targetRow, $headers["Expected Result"]).Value2 = "Automation scenario passes."
    $Sheet.Cells.Item($targetRow, $headers["Actual Result"]).Value2 = $Actual
    $Sheet.Cells.Item($targetRow, $headers["Evidence"]).Value2 = "$Evidence; Last run: $LastRunTime"
    $Sheet.Cells.Item($targetRow, $headers["Recommendation"]).Value2 = "Review Cucumber report and screenshot evidence, then verify whether this is a product bug, data issue, or automation issue."
    $Sheet.Cells.Item($targetRow, $headers["Status"]).Value2 = "New"
}

if (!(Test-Path -LiteralPath $WorkbookPath)) {
    throw "Workbook not found: $WorkbookPath"
}

if (!(Test-Path -LiteralPath $CucumberJsonPath)) {
    throw "Cucumber JSON not found: $CucumberJsonPath"
}

$features = Get-Content -Raw -LiteralPath $CucumberJsonPath | ConvertFrom-Json
$scenariosByLine = @{}

foreach ($feature in $features) {
    foreach ($element in @($feature.elements)) {
        if ($element.type -eq "scenario") {
            $scenariosByLine[[int]$element.line] = [pscustomobject]@{
                Status = Get-StepStatus $element
                Actual = Get-ElementActualResult $element
                Name = $element.name
            }
        }
    }
}

$caseMapping = @{
    "AUTH_GUI_001" = @{ Lines = @(12) }
    "AUTH_GUI_002" = @{ Lines = @(20) }
    "AUTH_GUI_003" = @{ Lines = @(21) }
    "AUTH_GUI_004" = @{ Lines = @(22) }
    "AUTH_GUI_005" = @{ Lines = @(23) }
    "HV_GUI_001" = @{ Lines = @(101) }
    "HV_GUI_002" = @{ Lines = @(114) }
    "HV_GUI_003" = @{ Lines = @(127) }
    "HV_GUI_004" = @{ Lines = @(128) }
    "HV_GUI_005" = @{ Lines = @(143) }
    "HV_GUI_006" = @{ Lines = @(158) }
    "HV_GUI_007" = @{ Lines = @(159) }
    "HV_GUI_008" = @{ Lines = @(180) }
    "HV_GUI_009" = @{ Lines = @(181) }
    "HV_GUI_010" = @{ Lines = @(196) }
    "HV_GUI_011" = @{ Lines = @(216) }
    "HV_GUI_012" = @{ Lines = @(232) }
    "HV_GUI_013" = @{ Lines = @(246) }
    "HV_GUI_014" = @{ Lines = @(261) }
    "HV_API_001" = @{ Lines = @(48) }
    "HV_API_002" = @{ Lines = @(59) }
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
            $result = Resolve-CaseResult $caseMapping[$testCaseId] $scenariosByLine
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
    Write-Output "Updated YoEdu Excel results: $WorkbookPath"
} finally {
    if ($workbook) {
        $workbook.Close($true) | Out-Null
        [System.Runtime.InteropServices.Marshal]::ReleaseComObject($workbook) | Out-Null
    }
    $excel.Quit()
    [System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel) | Out-Null
}
