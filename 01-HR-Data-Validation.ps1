# Validate fictional HR records before provisioning.
$ErrorActionPreference = "Stop"

$CsvPath = Join-Path $PSScriptRoot "../HR-Data/HR_Employee_Data_Sample.csv"
$HRData = Import-Csv -Path $CsvPath

$RequiredColumns = @(
    "EmployeeID", "FirstName", "LastName",
    "Department", "JobTitle", "Email"
)

if (-not $HRData -or $HRData.Count -eq 0) {
    throw "The HR CSV is empty."
}

$ActualColumns = @($HRData[0].PSObject.Properties.Name)
$MissingColumns = $RequiredColumns | Where-Object { $_ -notin $ActualColumns }

if ($MissingColumns) {
    throw "Missing CSV columns: $($MissingColumns -join ', ')"
}

$InvalidRows = foreach ($Row in $HRData) {
    $MissingValues = $RequiredColumns | Where-Object {
        [string]::IsNullOrWhiteSpace($Row.$_)
    }

    if ($MissingValues) {
        [pscustomobject]@{
            EmployeeID = $Row.EmployeeID
            Missing    = $MissingValues -join ", "
        }
    }
}

if ($InvalidRows) {
    $InvalidRows | Format-Table -AutoSize
    throw "Validation failed: required values are missing."
}

$DuplicateIDs = $HRData | Group-Object EmployeeID | Where-Object Count -gt 1
$DuplicateEmails = $HRData | Group-Object Email | Where-Object Count -gt 1

if ($DuplicateIDs) {
    $DuplicateIDs | Select-Object Name, Count | Format-Table -AutoSize
    throw "Validation failed: duplicate EmployeeID values found."
}

if ($DuplicateEmails) {
    $DuplicateEmails | Select-Object Name, Count | Format-Table -AutoSize
    throw "Validation failed: duplicate Email values found."
}

$UnsupportedDepartments = $HRData |
    Where-Object { $_.Department -notin @("Network", "Cybersecurity") }

if ($UnsupportedDepartments) {
    $UnsupportedDepartments | Format-Table EmployeeID, Department
    throw "Validation failed: unsupported department found."
}

Write-Host "HR data validation successful." -ForegroundColor Green
Write-Host "Total employees: $($HRData.Count)"
$HRData | Group-Object Department | Select-Object Name, Count | Format-Table -AutoSize
