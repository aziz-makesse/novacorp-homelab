# A executer sur DC01 (PowerShell administrateur) : structure Active Directory de NovaCorp
$base = "DC=novacorp,DC=local"

# 1. Unites d'organisation (OU) : les "dossiers" de l'annuaire
New-ADOrganizationalUnit -Name "NovaCorp" -Path $base
$root = "OU=NovaCorp,$base"
foreach ($ou in "Users","Computers","Groups","Admins","Servers") {
    New-ADOrganizationalUnit -Name $ou -Path $root
}
New-ADOrganizationalUnit -Name "Workstations" -Path "OU=Computers,$root"

# 2. Un service = une OU d'utilisateurs + un groupe global
$depts = "Direction","IT","Finance","RH","Commercial"
foreach ($d in $depts) {
    New-ADOrganizationalUnit -Name $d -Path "OU=Users,$root"
    New-ADGroup -Name "GG_$d" -GroupScope Global -GroupCategory Security -Path "OU=Groups,$root"
}

# 3. Utilisateurs (prenom, nom, service)
#    Le mot de passe initial n'est pas ecrit dans le script : il est demande a l'execution.
$pwd = Read-Host "Mot de passe initial des employes" -AsSecureString
$users = @(
 @("Karim","Benali","Direction"), @("Amina","Haddad","Direction"),
 @("Aziz","Makesse","IT"),        @("Lina","Boudiaf","IT"),
 @("Sofiane","Kaci","Finance"),   @("Nadia","Rahmani","Finance"),
 @("Walid","Cherif","RH"),        @("Samia","Ouali","RH"),
 @("Rafik","Amrani","Commercial"),@("Meriem","Saidi","Commercial")
)
foreach ($u in $users) {
    $sam = ($u[0].Substring(0,1) + "." + $u[1]).ToLower()
    New-ADUser -Name "$($u[0]) $($u[1])" -GivenName $u[0] -Surname $u[1] `
        -SamAccountName $sam -UserPrincipalName "$sam@novacorp.local" `
        -Path "OU=$($u[2]),OU=Users,$root" -Department $u[2] `
        -AccountPassword $pwd -Enabled $true
    Add-ADGroupMember -Identity "GG_$($u[2])" -Members $sam
}

# 4. Compte administrateur separe du compte de tous les jours (bonne pratique)
$admPwd = Read-Host "Mot de passe du compte administrateur adm.aziz" -AsSecureString
New-ADUser -Name "Admin Aziz Makesse" -SamAccountName "adm.aziz" `
    -UserPrincipalName "adm.aziz@novacorp.local" -Path "OU=Admins,$root" `
    -AccountPassword $admPwd -Enabled $true
Add-ADGroupMember -Identity "Domain Admins" -Members "adm.aziz"
