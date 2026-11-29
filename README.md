
# Active Directory Deployment and Administration in Microsoft Azure

## Project Overview

In this project, I built and configured an Active Directory environment in Microsoft Azure using Windows Server 2022 and Windows 11 Pro.

I deployed two virtual machines on the same Azure virtual network, configured private networking and DNS, and promoted a Windows Server virtual machine to a Domain Controller.

I then created a new Active Directory forest, organized users and computers into Organizational Units (OUs), configured domain administrator privileges, and joined a Windows 11 workstation to the domain.

Finally, I used PowerShell to create 10 employee accounts, configured Remote Desktop permissions, and successfully authenticated to the domain-joined workstation using a standard employee account.

## Technologies Used

- Microsoft Azure
- Windows Server 2022
- Windows 11 Pro
- Active Directory Domain Services (AD DS)
- Active Directory Users and Computers (ADUC)
- DNS
- PowerShell
- Remote Desktop Protocol (RDP)

## Lab Environment

| Component | Configuration |
|---|---|
| Resource Group | Active-Directory-Lab |
| Azure Region | East US 2 |
| Virtual Network | AD-Lab-VNet |
| Address Space | 10.0.0.0/16 |
| Subnet | 10.0.0.0/24 |
| Domain Controller | DC-1 |
| DC-1 Operating System | Windows Server 2022 |
| DC-1 Private IP | 10.0.0.4 |
| Client Workstation | Client-1 |
| Client Operating System | Windows 11 Pro |
| Client-1 Private IP | 10.0.0.5 |
| Active Directory Domain | mydomain.com |

---

## 1. Configure Azure Infrastructure

### 1.1 Create the Resource Group

1. Opened the Microsoft Azure Portal and navigated to **Resource groups**.
2. Selected **Create** and entered `Active-Directory-Lab` as the resource group name.
3. Selected **East US 2** as the region.
4. Reviewed the configuration and created the resource group.

![Azure Resource Group](images/01-resource-group.png)

### 1.2 Create the Virtual Network and Subnet

1. Navigated to **Virtual networks** in the Azure Portal.
2. Created a virtual network named `AD-Lab-VNet` in the `Active-Directory-Lab` resource group.
3. Configured the address space as `10.0.0.0/16`.
4. Created the `default` subnet using `10.0.0.0/24`.
5. Reviewed the settings and deployed the virtual network.

![Virtual Network and Subnet](images/02-virtual-network-and-subnet.png)

### 1.3 Deploy DC-1 (Windows Server 2022)

1. Navigated to **Virtual machines → Create**.
2. Selected the `Active-Directory-Lab` resource group.
3. Named the virtual machine `DC-1`.
4. Selected **Windows Server 2022 Datacenter: Azure Edition**.
5. Chose the `Standard_B2ms` size (2 vCPUs, 8 GiB RAM).
6. Connected the VM to `AD-Lab-VNet` and its `default` subnet.
7. Completed deployment and verified the VM was running.

![DC-1 Virtual Machine](images/03-dc1-vm.png)

### 1.4 Configure DC-1's Static Private IP Address

1. Opened **DC-1 → Networking** and selected the network interface.
2. Navigated to **IP configurations → ipconfig1**.
3. Changed the private IP allocation to **Static**.
4. Retained the private IP address `10.0.0.4`.
5. Saved the configuration.

![DC-1 Static Private IP](images/04-dc1-static-private-ip.png)

### 1.5 Deploy Client-1 (Windows 11 Pro)

1. Created another Azure virtual machine named `Client-1`.
2. Selected **Windows 11 Pro** as the operating system.
3. Chose the `Standard_B2ms` size (2 vCPUs, 8 GiB RAM).
4. Placed Client-1 in the same virtual network and subnet as DC-1.
5. Completed deployment and verified its private IP address was `10.0.0.5`.

![Client-1 Virtual Machine](images/05-client1-vm.png)

### 1.6 Configure Client-1 DNS

1. Opened Client-1's network interface in the Azure Portal.
2. Navigated to **DNS servers**.
3. Changed the DNS configuration to **Custom**.
4. Entered DC-1's private IP address: `10.0.0.4`.
5. Saved the settings and restarted Client-1.

![Client-1 DNS Configuration](images/06-client1-dns-config.png)

### 1.7 Verify IP Configuration

1. Connected to Client-1 using Remote Desktop.
2. Opened Command Prompt.
3. Executed:

   ```cmd
   ipconfig /all
   ```

4. Verified that the DNS server was configured as `10.0.0.4`.

![IP Configuration Verification](images/07-client-ip-config-verification.png)

### 1.8 Test Connectivity Between Client-1 and DC-1

1. Opened Command Prompt on Client-1.
2. Executed:

   ```cmd
   ping 10.0.0.4
   ```

3. Confirmed successful replies from DC-1.

![Client-1 Ping DC-1](images/08-client-ping-dc1.png)


---

## 2. Install Active Directory Domain Services and Configure DC-1

### 2.1 Install Active Directory Domain Services (AD DS)

1. Connected to DC-1 using Remote Desktop.
2. Opened **Server Manager** and selected **Manage → Add Roles and Features**.
3. Chose **Role-based or feature-based installation**.
4. Selected DC-1 from the server pool.
5. Under **Server Roles**, selected **Active Directory Domain Services**.
6. Accepted the additional required features.
7. Continued through the installation wizard and installed the AD DS role.

![AD DS Role Installation](images/09-adds-role-install.png)

### 2.2 Promote DC-1 to a Domain Controller

1. In Server Manager, clicked the notification flag and selected **Promote this server to a domain controller**.
2. Selected **Add a new forest**.
3. Entered `mydomain.com` as the root domain name.
4. Configured the following domain controller options:
   - Forest functional level: Windows Server 2016
   - Domain functional level: Windows Server 2016
   - DNS Server: Enabled
   - Global Catalog: Enabled
   - Read-only Domain Controller: Disabled
5. Configured a Directory Services Restore Mode (DSRM) password.
6. Left DNS delegation disabled because this was a new isolated Active Directory environment.
7. Confirmed the NetBIOS domain name was `MYDOMAIN`.
8. Kept the default database, log, and SYSVOL paths.
9. Reviewed the configuration, completed the prerequisites check, and installed the domain controller.
10. Allowed DC-1 to restart after promotion.

![Domain Controller Promotion](images/10-domain-controller-promotion.png)

### 2.3 Verify the Active Directory Domain

1. Reconnected to DC-1 after the restart using domain administrator credentials.
2. Opened **Server Manager → Tools → Active Directory Users and Computers**.
3. Expanded the newly created `mydomain.com` domain.
4. Verified that the default Active Directory containers were present, including:
   - Builtin
   - Computers
   - Domain Controllers
   - ForeignSecurityPrincipals
   - Managed Service Accounts
   - Users

This confirmed that the domain was accessible through Active Directory Users and Computers.

![Active Directory Domain Verification](images/11-active-directory-domain.png)


---

## 3. Active Directory User and Computer Administration

### 3.1 Create Organizational Units (OUs)

1. On DC-1, opened **Server Manager → Tools → Active Directory Users and Computers (ADUC)**.
2. Expanded the `mydomain.com` domain.
3. Right-clicked the domain and selected **New → Organizational Unit**.
4. Created an OU named `_EMPLOYEES`.
5. Repeated the process to create an OU named `_ADMINS`.
6. Verified that both organizational units appeared under `mydomain.com`.

These OUs separate standard employee accounts from administrative accounts.

![Active Directory Organizational Units](images/12-active-directory-org-units.png)

### 3.2 Create a Domain Administrator Account

1. In ADUC, opened the `_ADMINS` organizational unit.
2. Right-clicked the OU and selected **New → User**.
3. Created a user with the following information:
   - First name: `Jane`
   - Last name: `Doe`
   - User logon name: `jane_admin`
4. Configured a password and enabled the account.
5. Opened **Jane Doe → Properties → Member Of**.
6. Clicked **Add**, entered `Domain Admins`, and selected **Check Names**.
7. Added Jane Doe to the Domain Admins security group.
8. Signed in to DC-1 using `MYDOMAIN\jane_admin` to verify successful authentication.

Membership in Domain Admins grants extensive administrative privileges across the domain.

![Domain Administrator Group Membership](images/13-domain-admin-account.png)

### 3.3 Join Client-1 to the Active Directory Domain

1. Connected to Client-1 through Remote Desktop using its original local administrator account.
2. Opened **System Properties → Computer Name → Change**.
3. Under **Member of**, selected **Domain**.
4. Entered `mydomain.com` as the domain name.
5. When prompted, entered `MYDOMAIN\jane_admin` and the account password.
6. Received the **Welcome to the mydomain.com domain** confirmation.
7. Restarted Client-1 to complete the domain join.

![Client-1 Domain Join Confirmation](images/14-client1-domain-join.png)

### 3.4 Verify and Organize Client-1 in Active Directory

1. Returned to DC-1 and opened **Active Directory Users and Computers**.
2. Expanded `mydomain.com` and selected the **Computers** container.
3. Verified that `client-1` appeared as a computer object.
4. Right-clicked `mydomain.com` and created a new Organizational Unit named `_CLIENTS`.
5. Right-clicked the `client-1` computer object and selected **Move**.
6. Selected `_CLIENTS` as the destination OU.
7. Opened `_CLIENTS` and verified that `client-1` appeared inside it.

Moving Client-1 into a dedicated OU provides a logical structure for managing domain-joined workstations.

![Client-1 in Active Directory](images/15-client1-active-directory.png)


---

## 4. Remote Desktop Access, PowerShell Automation, and User Authentication

### 4.1 Configure Remote Desktop Access for Domain Users

1. Connected to Client-1 using Remote Desktop and signed in as `MYDOMAIN\jane_admin`.
2. Opened **Settings → System → Remote Desktop**.
3. Verified that Remote Desktop was enabled.
4. Selected **Remote Desktop users**.
5. Clicked **Add** and entered `MYDOMAIN\Domain Users`.
6. Selected **Check Names** to verify the security group.
7. Added the group and confirmed it appeared in the authorized Remote Desktop Users list.

This allowed standard domain users to connect remotely to Client-1 without granting them local administrator privileges.

For this isolated lab, I granted RDP access to Domain Users. In a production environment, access should be restricted to a dedicated group of authorized users.

![Domain Users Remote Desktop Access](images/16-domain-users-rdp-access.png)

### 4.2 Automate Employee Account Creation with PowerShell

1. Connected to DC-1 using Remote Desktop and signed in as `MYDOMAIN\jane_admin`.
2. Opened **Windows PowerShell ISE as Administrator**.
3. Created a PowerShell script to automate the creation of Active Directory employee accounts.
4. Configured the script to create 10 test accounts within the `_EMPLOYEES` Organizational Unit.
5. Used randomly generated first and last names to generate usernames.
6. Used the `New-ADUser` command to configure account properties, assign passwords, and enable the accounts.
7. Executed the script to create the employee accounts.
8. Opened **Active Directory Users and Computers (ADUC)**.
9. Navigated to the `_EMPLOYEES` Organizational Unit.
10. Verified that all 10 employee accounts appeared in the correct OU.

The PowerShell script automated a repetitive administrative task that would otherwise require creating each employee account manually.

![PowerShell Created Active Directory Users](images/17-powershell-created-ad-users.png)

#### PowerShell User Provisioning Script

The script uses several PowerShell concepts to automate account creation:

- **Variables:** Define the password and number of accounts to create.
- **Functions:** Generate random first and last names.
- **Loops:** Repeat the user creation process.
- **New-ADUser:** Create and configure Active Directory user accounts.
- **Organizational Unit Paths:** Place accounts directly into `_EMPLOYEES`.

**[View PowerShell User Provisioning Script](scripts/create-ad-users.ps1)**

The published script is intended for demonstration in an isolated Active Directory lab. Credentials should not be stored in a public repository.



### 4.3 Verify Standard Domain User Authentication

1. Opened Remote Desktop Connection from the local computer.
2. Connected to Client-1 using a newly created standard domain account.
3. Signed in with the username `MYDOMAIN\fefana.nawy` and the assigned password.
4. Successfully accessed the Windows 11 desktop.
5. Opened Command Prompt and executed:

   ```cmd
   whoami
   ```

6. Confirmed that Windows returned:

   ```text
   mydomain\fefana.nawy
   ```

This verified that the newly created Active Directory account could successfully authenticate and establish a Remote Desktop session on Client-1.

![Standard Domain User Login Verification](images/18-standard-domain-user-login.png)
