<#
.SYNOPSIS
  Crea usuarios de Active Directory desde un CSV, cada uno en la OU de su departamento.
.EXAMPLE
  .\Alta-UsuariosAD.ps1 -Csv .\usuarios.csv -Dominio "empresa.local"
#>
param(
    [Parameter(Mandatory)] [string]$Csv,
    [Parameter(Mandatory)] [string]$Dominio
)

Import-Module ActiveDirectory
$DN = ($Dominio.Split('.') | ForEach-Object { "DC=$_" }) -join ','
$ClaveInicial = ConvertTo-SecureString "Cambiar.2026!" -AsPlainText -Force

foreach ($u in Import-Csv $Csv) {
    $OU = "OU=$($u.Departamento),$DN"

    # Crear la OU si no existe
    if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$OU'" -ErrorAction SilentlyContinue)) {
        New-ADOrganizationalUnit -Name $u.Departamento -Path $DN
        Write-Host "OU creada: $($u.Departamento)" -ForegroundColor Cyan
    }

    # Crear el grupo del departamento si no existe
    $Grupo = "G_$($u.Departamento)"
    if (-not (Get-ADGroup -Filter "Name -eq '$Grupo'" -ErrorAction SilentlyContinue)) {
        New-ADGroup -Name $Grupo -GroupScope Global -Path $OU
    }

    if (Get-ADUser -Filter "SamAccountName -eq '$($u.Usuario)'" -ErrorAction SilentlyContinue) {
        Write-Host "Ya existe: $($u.Usuario)" -ForegroundColor Yellow
        continue
    }

    New-ADUser -Name "$($u.Nombre) $($u.Apellido)" `
        -GivenName $u.Nombre -Surname $u.Apellido `
        -SamAccountName $u.Usuario -UserPrincipalName "$($u.Usuario)@$Dominio" `
        -Department $u.Departamento -Path $OU `
        -AccountPassword $ClaveInicial -ChangePasswordAtLogon $true -Enabled $true

    Add-ADGroupMember -Identity $Grupo -Members $u.Usuario
    Write-Host "Creado: $($u.Usuario) en $($u.Departamento)" -ForegroundColor Green
}
