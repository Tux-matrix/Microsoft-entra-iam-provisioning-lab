 foreach ($person in $HRData) {
>> 
>>     $upn = "$($person.EmployeeID.ToLower())@$tenantDomain"
>> 
>>     # Check whether the employee account already exists
>>     $existingUser = Get-MgUser -Filter "userPrincipalName eq '$upn'"
>> 
>>     if ($existingUser) {
>>         Write-Host "SKIPPED: $upn already exists" -ForegroundColor Yellow
>>         $user = $existingUser
>>     }
>>     else {
>>         # Generate a temporary password
>>         $chars = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#$%*-_'
>>         $tempPassword = -join (1..20 | ForEach-Object {
>>             $chars[(Get-Random -Minimum 0 -Maximum $chars.Length)]
>>         })
>> 
>>         $passwordProfile = @{
>>             Password = $tempPassword
>>             ForceChangePasswordNextSignIn = $true
>>         }
>> 
>>         # Create Entra ID user
>>         $user = New-MgUser `
>>             -AccountEnabled:$true `
>>             -DisplayName "$($person.FirstName) $($person.LastName)" `
>>             -GivenName $person.FirstName `
>>             -Surname $person.LastName `
>>             -Department $person.Department `
>>             -JobTitle $person.JobTitle `
>>             -MailNickname $person.EmployeeID.ToLower() `
>>             -UserPrincipalName $upn `
>>             -PasswordProfile $passwordProfile
>> 
>>         Write-Host "CREATED: $upn" -ForegroundColor Green
>> 
>>         # Clear temporary password variables
>>         $tempPassword = $null
>>         $passwordProfile = $null
>>     }
>> 
>>     # Select the correct department group
>>     if ($person.Department -eq "Network") {
>>         $targetGroup = $networkGroup
>>     }
>>     elseif ($person.Department -eq "Cybersecurity") {
>>         $targetGroup = $cyberGroup
>>     }
>>     else {
>>         Write-Host "ERROR: Unknown department for $upn" -ForegroundColor Red
>>         continue
>>     }
>> 
>>     # Check existing group membership before adding
>>     $members = Get-MgGroupMember -GroupId $targetGroup.Id -All
>>     $alreadyMember = $members.Id -contains $user.Id
>> 
>>     if (-not $alreadyMember) {
>>         New-MgGroupMemberByRef `
>>             -GroupId $targetGroup.Id `
>>             -OdataId "https://graph.microsoft.com/v1.0/directoryObjects/$($user.Id)"
>> 
>>         Write-Host "ADDED TO GROUP: $upn -> $($targetGroup.DisplayName)" -ForegroundColor Cyan
>>     }
>>     else {
>>         Write-Host "ALREADY A MEMBER: $upn" -ForegroundColor Yellow
>>     }
>> }
