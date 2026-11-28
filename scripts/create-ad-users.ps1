# Active Directory lab: create 10 standard employee accounts.
# Run from an elevated PowerShell session on a domain controller
# with the ActiveDirectory module available.

Import-Module ActiveDirectory -ErrorAction Stop

$NumberOfAccountsToCreate = 10
$Domain = Get-ADDomain
$OuPath = "OU=_EMPLOYEES,$($Domain.DistinguishedName)"

# Prompt instead of storing a password in this file.
$Password = Read-Host "Enter a strong temporary password for lab accounts" -AsSecureString

function New-RandomLabName {
    $Consonants = @('b','c','d','f','g','h','j','k','l','m','n','p','q','r','s','t','v','w','x','z')
    $Vowels = @('a','e','i','o','u','y')
    $Length = Get-Random -Minimum 3 -Maximum 7
    $Name = ''

    for ($Index = 0; $Index -lt $Length; $Index++) {
        if ($Index % 2 -eq 0) {
            $Name += Get-Random -InputObject $Consonants
        }
        else {
            $Name += Get-Random -InputObject $Vowels
        }
    }

    return $Name
}

# Stop if the target organizational unit is missing.
Get-ADOrganizationalUnit -Identity $OuPath -ErrorAction Stop | Out-Null

$Created = 0

while ($Created -lt $NumberOfAccountsToCreate) {
    $FirstName = New-RandomLabName
    $LastName = New-RandomLabName
    $Username = "$FirstName.$LastName"

    # A random name may already exist; try another one if so.
    if (Get-ADUser -Filter "SamAccountName -eq '$Username'") {
        continue
    }

    try {
        New-ADUser `
            -Name $Username `
            -SamAccountName $Username `
            -UserPrincipalName "$Username@$($Domain.DNSRoot)" `
            -GivenName $FirstName `
            -Surname $LastName `
            -DisplayName $Username `
            -AccountPassword $Password `
            -Path $OuPath `
            -Enabled $true `
            -ErrorAction Stop

        $Created++
        Write-Host "Created user: $Username" -ForegroundColor Cyan
    }
    catch {
        Write-Warning "Failed to create ${Username}: $_"
        break
    }
}

Write-Host "Successfully created $Created account(s)." -ForegroundColor Green

