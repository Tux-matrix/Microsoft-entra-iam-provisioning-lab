# Create the department security groups if they do not already exist.
$ErrorActionPreference = "Stop"

# Sign in with an account authorized to create groups.
Connect-MgGraph -Scopes "Group.ReadWrite.All" -NoWelcome

$GroupDefinitions = @(
    @{
        DisplayName = "LAB-2026-Network"
        Description = "Network Department employees - IAM provisioning project"
        MailNickname = "LABNetwork2026"
    },
    @{
        DisplayName = "LAB-2026-Cybersecurity"
        Description = "Cybersecurity Department employees - IAM provisioning project"
        MailNickname = "LABCyber2026"
    }
)

foreach ($Definition in $GroupDefinitions) {
    $ExistingGroup = Get-MgGroup -Filter "displayName eq '$($Definition.DisplayName)'"

    if ($ExistingGroup) {
        Write-Host "Group already exists: $($Definition.DisplayName)" -ForegroundColor Yellow
    }
    else {
        New-MgGroup `
            -DisplayName $Definition.DisplayName `
            -Description $Definition.Description `
            -MailEnabled:$false `
            -MailNickname $Definition.MailNickname `
            -SecurityEnabled:$true | Out-Null

        Write-Host "Created group: $($Definition.DisplayName)" -ForegroundColor Green
    }
}

Write-Host "Group setup completed."
