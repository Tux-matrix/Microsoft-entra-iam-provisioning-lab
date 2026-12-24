
$HRData = Import-Csv "../HR-Data/HR_Employee_Data.csv"

# Display employee records
$HRData | Format-Table EmployeeID,FirstName,LastName,Department

# Total employee count
$HRData.Count

# Department-wise employee count
$HRData | Group-Object Department | Select-Object Name,Count

# Check required fields
$HRData | Where-Object {
    [string]::IsNullOrWhiteSpace($_.EmployeeID) -or
    [string]::IsNullOrWhiteSpace($_.FirstName) -or
    [string]::IsNullOrWhiteSpace($_.Department)
}

# Check duplicate Employee IDs
$HRData | Group-Object EmployeeID | Where-Object Count -gt 1

# Check duplicate email addresses
$HRData | Group-Object Email | Where-Object Count -gt 1
