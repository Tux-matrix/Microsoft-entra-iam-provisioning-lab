
# Microsoft Entra ID - Single Employee Provisioning

# Step 1: Import HR employee data
$HRData = Import-Csv "../HR-Data/HR_Employee_Data.csv"

# Step 2: Enter Employee ID
$EmployeeID = "N001"

# Step 3: Find employee details
$Employee = $HRData | Where-Object {
    $_.EmployeeID -eq $EmployeeID
}

if (-not $Employee) {
    Write-Host "Employee not found in HR data" -ForegroundColor Red
    return
}

# Step 4: Generate User Principal Name
$tenantDomain = "udhayakumarm29outlook.onmicrosoft.com"

$UPN = "$($Employee.EmployeeID.ToLower())@$tenantDomain"

# Step 5: Check whether user already exists
$ExistingUser = Get-MgUser -Filter "userPrincipalName eq '$UPN'"

if ($ExistingUser) {
    Write-Host "Employee account already exists: $UPN" -ForegroundColor Yellow
    return
}

# Step 6: Generate temporary password
$Password = -join ((65..90) + (97..122) + (48..57) |
    Get-Random -Count 16 | ForEach-Object {[char]$_})

# Step 7: Configure password profile
$PasswordProfile = @{
    Password = $Password
    ForceChangePasswordNextSignIn = $true
}

# Step 8: Create employee account
$User = New-MgUser `
    -AccountEnabled:$true `
    -DisplayName "$($Employee.FirstName) $($Employee.LastName)" `
    -GivenName $Employee.FirstName `
    -Surname $Employee.LastName `
    -UserPrincipalName $UPN `
    -MailNickname $Employee.EmployeeID.ToLower() `
    -Department $Employee.Department `
    -JobTitle $Employee.JobTitle `
    -PasswordProfile $PasswordProfile

# Step 9: Display provisioning result
$User | Select-Object DisplayName,UserPrincipalName,Id,Department,JobTitle

# Step 10: Clear temporary password variables
Remove-Variable Password,PasswordProfile -ErrorAction SilentlyContinue

Write-Host "Employee provisioning completed successfully." -ForegroundColor Green
