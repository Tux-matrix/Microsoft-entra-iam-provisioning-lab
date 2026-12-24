# Microsoft Entra ID – HR-Driven User Provisioning and Department-Based Access Management

## 1. Project Overview

This project demonstrates an Identity and Access Management (IAM) workflow using Microsoft Entra ID, PowerShell 7, and Microsoft Graph.

The objective is to automate employee account provisioning using HR employee data stored in a CSV file.

The project simulates a company with two departments:

- Network
- Cybersecurity

Based on employee department information, the PowerShell automation creates user accounts in Microsoft Entra ID and assigns employees to their corresponding security groups.

This project is designed as a practical IAM administration lab to understand how organizations manage employee identities and department-based access.

## 2. Project Objectives

- Automate employee account creation using HR data.
- Validate employee information before provisioning.
- Identify duplicate employee records.
- Create department-based security groups.
- Automatically assign users to appropriate groups.
- Manage user identities through Microsoft Graph.
- Understand user provisioning and group-based access management.
- Practise IAM administration using PowerShell.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Ubuntu Linux | Lab operating system |
| PowerShell 7 | Automation and scripting |
| Microsoft Entra ID Free | Identity management |
| Microsoft Graph PowerShell SDK | Entra ID administration |
| CSV | HR employee data source |
| GitHub | Project documentation and version control |

## 4. Project Architecture

HR Employee CSV  
↓  
PowerShell Data Import  
↓  
Employee Data Validation  
↓  
Microsoft Graph Authentication  
↓  
Microsoft Entra ID User Provisioning  
↓  
Department-Based Group Assignment  
↓  
Verification of Users and Group Membership

## 5. HR Employee Data

The project uses fictional employee information stored in a CSV file.

**CSV columns:**

- EmployeeID
- FirstName
- LastName
- Department
- JobTitle
- Email

**Sample departments:**

| Department | Employees |
|---|---:|
| Network | 5 |
| Cybersecurity | 5 |
| Total | 10 |

The employee UPNs are generated using the lab's Microsoft Entra tenant domain.

All employee records are fictional and created for educational purposes.

## 6. Implementation

### Phase 1 – HR Data Validation

- Imported HR records using `Import-Csv`.
- Checked employee record count.
- Verified required employee attributes.
- Checked duplicate Employee IDs.
- Checked duplicate email values.
- Grouped employee records by department.

### Phase 2 – Microsoft Graph Authentication

- Installed and used the Microsoft Graph PowerShell SDK.
- Connected to Microsoft Entra ID using PowerShell.
- Used delegated Microsoft Graph permissions.
- Verified the authenticated tenant and account.

### Phase 3 – Security Group Creation

Created two department-based security groups:

- LAB-2026-Network
- LAB-2026-Cybersecurity

These groups organize employees according to their departments.

### Phase 4 – Employee User Provisioning

- Created employee accounts in Microsoft Entra ID.
- Generated temporary passwords.
- Enabled the option to require password change at first sign-in.
- Used EmployeeID to generate unique user principal names.
- Checked whether an account already existed before creating it.

### Phase 5 – Bulk User Provisioning

Developed a PowerShell automation workflow that:

1. Reads employee records from the HR CSV file.
2. Generates the employee UPN.
3. Checks for an existing user account.
4. Creates the account if it does not exist.
5. Identifies the employee's department.
6. Selects the corresponding security group.
7. Checks existing group membership.
8. Adds the employee to the appropriate group when necessary.

## 7. IAM Concepts Practised

- Identity Lifecycle Management
- User Provisioning
- Authentication
- Authorization
- Role-Based Access Control (RBAC) fundamentals
- Security Group Management
- Group-Based Access Assignment
- Least Privilege Principle
- HR-Driven Identity Management

## 8. Project Folder Structure

```text
Microsoft-Entra-IAM-Project/
│
├── README.md
│
├── HR-Data/
│   └── HR_Employee_Data_Sample.csv
│
├── Scripts/
│   ├── 01-HR-Data-Validation.ps1
│   ├── 02-Create-Security-Groups.ps1
│   ├── 03-Create-Employee.ps1
│   └── 04-Bulk-Provisioning.ps1
│
├── Documentation/
│   └── Project_Documentation.pdf
│
└── Screenshots/
    ├── Security-Groups.png
    ├── Employee-Accounts.png
    └── Group-Membership.png
```

## 9. Future Improvements

The following features are planned for future development:

- Mover process: Update employee department and group membership when an employee changes departments.
- Leaver process: Disable employee accounts when an employee leaves the organization.
- Automated access removal.
- User lifecycle auditing.
- Improved error handling and provisioning reports.
- Application access assignment and testing.

## 10. Security Considerations

- Used fictional employee records.
- No real employee information is included.
- No passwords, access tokens, or credentials should be uploaded.
- Tenant-specific information should be replaced with placeholders in public documentation.
- Temporary passwords should never be displayed or committed to GitHub.
- Use least-privilege permissions when administering identities.

## 11. Learning Outcomes

Through this project, I gained practical experience in:

- Microsoft Entra ID administration.
- PowerShell automation on Ubuntu Linux.
- Microsoft Graph PowerShell SDK.
- HR-based user provisioning.
- Security group creation and management.
- Department-based group membership automation.
- IAM identity lifecycle concepts.

## 12. Project Disclaimer

This is a personal learning and portfolio project developed in a test Microsoft Entra ID environment.

It is not a production IAM implementation. All employee information is fictional.

**Project Status:** Initial user provisioning and department-based group assignment implemented. Mover and Leaver workflows are planned enhancements.
