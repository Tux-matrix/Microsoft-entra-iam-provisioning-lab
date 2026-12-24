# Bulk-provision all employees from the fictional HR CSV.
$ErrorActionPreference = "Stop"

# Replace this with your own Entra tenant's verified onmicrosoft.com domain.
$TenantDomain = "YOUR-TENANT.onmicrosoft.com"

$CsvPath = Join-Path $PSScriptRoot "../HR-Data/HR_Employee_Data_Sample.csv"
$HRData = Import-Csv -Path $CsvPath

if (-not $HRData -or $HRData.Count -eq 0) {
    throw "The HR CSV is empty."
}

Connect-MgGraph `
    -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "GroupMember.ReadWrite.All" `
    -NoWelcome

$GroupMap = @{
    Network = (Get-MgGroup -Filter "displayName eq 'LAB-2026-Network'")
    Cybersecurity = (Get-MgGroup -Filter "displayName eq 'LAB-2026-Cybersecurity'")
}

foreach ($Department in $GroupMap.Keys) {
    if (-not $GroupMap[$Department]) {
        throw "Missing group for department '$Department'. Run 02-Create-Security-Groups.ps1 first."
    }
}

$Results = foreach ($Employee in $HRData) {
    try {
        if ($Employee.Department -notin $GroupMap.Keys) {
            throw "Unsupported department: $($Employee.Department)"
        }

        $UPN = "$($Employee.EmployeeID.ToLower())@$TenantDomain"
        $User = Get-MgUser -Filter "userPrincipalName eq '$UPN'"

        if (-not $User) {
            # Generate a temporary password in memory; never print or log it.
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
            $UserAction = "Created"
        }
        else {
            $UserAction = "Already existed"
        }

        $TargetGroup = $GroupMap[$Employee.Department]
        $Members = Get-MgGroupMember -GroupId $TargetGroup.Id -All

        if ($Members.Id -contains $User.Id) {
            $MembershipAction = "Already a member"
        }
        else {
            New-MgGroupMemberByRef `
                -GroupId $TargetGroup.Id `
                -OdataId "https://graph.microsoft.com/v1.0/directoryObjects/$($User.Id)"
            $MembershipAction = "Added to group"
        }

        [pscustomobject]@{
            EmployeeID = $Employee.EmployeeID
            UPN = $UPN
            Department = $Employee.Department
            UserAction = $UserAction
            MembershipAction = $MembershipAction
            Status = "Success"
        }
    }
    catch {
        [pscustomobject]@{
            EmployeeID = $Employee.EmployeeID
            UPN = "$($Employee.EmployeeID.ToLower())@$TenantDomain"
            Department = $Employee.Department
            UserAction = "Not completed"
            MembershipAction = "Not completed"
            Status = "Failed: $($_.Exception.Message)"
        }
    }
}

$Results | Format-Table -AutoSize
$Results | Export-Csv -Path (Join-Path $PSScriptRoot "../provisioning-results.csv") -NoTypeInformation

Write-Host "Bulk provisioning run completed. Review provisioning-results.csv." -ForegroundColor Green
