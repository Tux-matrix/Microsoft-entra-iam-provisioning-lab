# Provision one employee: pass an EmployeeID from the sample HR CSV.
param(
    [Parameter(Mandatory = $true)]
    [string]$EmployeeID,

    [Parameter(Mandatory = $true)]
    [string]$TenantDomain
)

$ErrorActionPreference = "Stop"

$CsvPath = Join-Path $PSScriptRoot "../HR-Data/HR_Employee_Data_Sample.csv"
$HRData = Import-Csv -Path $CsvPath
$Employee = $HRData | Where-Object EmployeeID -eq $EmployeeID

if (-not $Employee) {
    throw "EmployeeID '$EmployeeID' was not found in the HR CSV."
}

$UPN = "$($Employee.EmployeeID.ToLower())@$TenantDomain"

Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "GroupMember.ReadWrite.All" -NoWelcome

$ExistingUser = Get-MgUser -Filter "userPrincipalName eq '$UPN'"

if ($ExistingUser) {
    $User = $ExistingUser
    Write-Host "User already exists: $UPN" -ForegroundColor Yellow
}
else {
    # Generate a temporary password in memory. It is not printed or saved.
    $Bytes = New-Object byte[] 24
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($Bytes)
    $TemporaryPassword = [Convert]::ToBase64String($Bytes) + "aA1!"

    $PasswordProfile = @{
        Password = $TemporaryPassword
        ForceChangePasswordNextSignIn = $true
    }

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

    Remove-Variable TemporaryPassword, PasswordProfile, Bytes -ErrorAction SilentlyContinue
    Write-Host "Created user: $UPN" -ForegroundColor Green
}

$GroupName = switch ($Employee.Department) {
    "Network"      { "LAB-2026-Network" }
    "Cybersecurity" { "LAB-2026-Cybersecurity" }
}

$Group = Get-MgGroup -Filter "displayName eq '$GroupName'"
if (-not $Group) {
    throw "Required group '$GroupName' was not found. Run 02-Create-Security-Groups.ps1 first."
}

$Members = Get-MgGroupMember -GroupId $Group.Id -All
if ($Members.Id -contains $User.Id) {
    Write-Host "User is already a member of $GroupName." -ForegroundColor Yellow
}
else {
    New-MgGroupMemberByRef `
        -GroupId $Group.Id `
        -OdataId "https://graph.microsoft.com/v1.0/directoryObjects/$($User.Id)"
    Write-Host "Added user to $GroupName." -ForegroundColor Green
}

Write-Host "Single-user provisioning completed for $UPN."
