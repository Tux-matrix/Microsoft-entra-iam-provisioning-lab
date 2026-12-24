
$networkGroup = New-MgGroup `
    -DisplayName "LAB-2026-Network" `
    -Description "Network Department employees - IAM provisioning project" `
    -MailEnabled:$false `
    -MailNickname "LABNetwork2026" `
    -SecurityEnabled:$true

$cyberGroup = New-MgGroup `
    -DisplayName "LAB-2026-Cybersecurity" `
    -Description "Cybersecurity Department employees - IAM provisioning project" `
    -MailEnabled:$false `
    -MailNickname "LABCyber2026" `
    -SecurityEnabled:$true
