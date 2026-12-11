# CriarVM-Teste.ps1
# Cria uma maquina virtual Hyper-V para testar o autounattend-oficial.xml antes de
# formatar o PC de verdade. Rode no PowerShell COMO ADMINISTRADOR, depois de ativar o
# Hyper-V e reiniciar.
#
# Uso:
#   .\CriarVM-Teste.ps1 -IsoWindows 'C:\Users\SeuUsuario\Downloads\Win10_22H2_English_x64.iso'
#
# O que ele faz:
#   1. Cria um ISO pequeno contendo so o XML, renomeado para autounattend.xml
#      (o instalador do Windows procura esse arquivo na raiz de todos os drives de DVD).
#   2. Cria a VM "Teste-XML": geracao 2, 8 GB de RAM, 4 processadores, disco de 100 GB
#      (cresce conforme o uso), TPM virtual e Secure Boot (requisitos do Windows 11),
#      virtualizacao aninhada (para o WSL2 funcionar dentro da VM).
#   3. Deixa a placa de rede DESCONECTADA, simulando o cabo de rede fora durante a instalacao.
#
# Com -SemRequisitos a VM e criada SEM TPM e SEM Secure Boot, simulando um PC antigo,
# para testar a variante sem requisitos (hoje fora de uso, em 9-legado\xmls-fora-de-uso):
#   .\CriarVM-Teste.ps1 -IsoWindows '...iso' -Xml '...\autounattend-sem-requisitos.xml' -SemRequisitos

param(
    [Parameter(Mandatory)][string]$IsoWindows,
    [string]$Xml,
    [string]$Nome = 'Teste-XML',
    [switch]$SemRequisitos
)
$ErrorActionPreference = 'Stop'

# Por padrao, usa o XML que esta na mesma pasta deste script.
# (No Windows PowerShell 5.1 a pasta do script nao fica disponivel dentro do bloco param.)
if (-not $Xml) {
    $pastaScript = Split-Path -Parent $MyInvocation.MyCommand.Definition
    $Xml = Join-Path $pastaScript 'autounattend-oficial.xml'
    if (-not (Test-Path -LiteralPath $Xml)) { $Xml = Join-Path $pastaScript 'autounattend.xml' }
    # Rodando de dentro do projeto (5-testes): usa o XML da pasta 1-pendrive
    if (-not (Test-Path -LiteralPath $Xml)) { $Xml = Join-Path $pastaScript '..\1-pendrive\autounattend-oficial.xml' }
}
Write-Host "ISO do Windows: $IsoWindows"
Write-Host "XML:            $Xml"

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Abra o PowerShell como Administrador e rode de novo.'
}
if (-not (Get-Command New-VM -ErrorAction SilentlyContinue)) { throw 'Hyper-V nao esta ativo. Ative-o e reinicie o PC primeiro.' }
if (-not (Test-Path -LiteralPath $IsoWindows)) { throw "ISO do Windows nao encontrado: $IsoWindows" }
if (-not (Test-Path -LiteralPath $Xml)) { throw "XML nao encontrado: $Xml" }
if (Get-VM -Name $Nome -ErrorAction SilentlyContinue) { throw "Ja existe uma VM chamada '$Nome'. Apague-a antes (veja o guia)." }

$pasta = Join-Path $env:PUBLIC "Documents\Hyper-V\$Nome"
New-Item -ItemType Directory -Path $pasta -Force | Out-Null

# --- 1. ISO com o autounattend.xml (usa o IMAPI2, que ja vem no Windows) ---
$tmp = Join-Path $pasta 'iso-conteudo'
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
Copy-Item -LiteralPath $Xml -Destination (Join-Path $tmp 'autounattend.xml') -Force
$isoXml = Join-Path $pasta 'autounattend.iso'

if (-not ('IsoGravador' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
public static class IsoGravador {
    public static void Gravar(string caminho, object imagem, int tamanhoBloco, int totalBlocos) {
        IStream origem = (IStream)imagem;
        byte[] buffer = new byte[tamanhoBloco];
        IntPtr lidos = Marshal.AllocHGlobal(4);
        try {
            using (FileStream destino = File.Create(caminho)) {
                for (int i = 0; i < totalBlocos; i++) {
                    origem.Read(buffer, tamanhoBloco, lidos);
                    destino.Write(buffer, 0, Marshal.ReadInt32(lidos));
                }
            }
        } finally { Marshal.FreeHGlobal(lidos); }
    }
}
'@
}
$fsi = New-Object -ComObject IMAPI2FS.MsftFileSystemImage
$fsi.FileSystemsToCreate = 3          # ISO9660 + Joliet
$fsi.VolumeName = 'AUTOUNATTEND'
$fsi.Root.AddTree($tmp, $false)
$img = $fsi.CreateResultImage()
[IsoGravador]::Gravar($isoXml, $img.ImageStream, $img.BlockSize, $img.TotalBlocks)
# O IMAPI2 continua segurando os arquivos de origem ate seus objetos COM serem liberados.
foreach ($o in @($img, $fsi)) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($o) }
$img = $null; $fsi = $null
[GC]::Collect(); [GC]::WaitForPendingFinalizers()
try { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction Stop }
catch { Write-Host "Aviso: nao deu para apagar a pasta temporaria $tmp (nao atrapalha; apague depois)." }
Write-Host "ISO do XML criado: $isoXml"

# --- 2. VM ---
New-VM -Name $Nome -Generation 2 -MemoryStartupBytes 8GB -Path $pasta `
       -NewVHDPath (Join-Path $pasta "$Nome.vhdx") -NewVHDSizeBytes 100GB | Out-Null
Set-VMMemory    -VMName $Nome -DynamicMemoryEnabled $false
Set-VMProcessor -VMName $Nome -Count 4 -ExposeVirtualizationExtensions $true
Set-VM          -Name $Nome -AutomaticCheckpointsEnabled $false
if ($SemRequisitos) {
    # PC antigo simulado: sem TPM e sem Secure Boot
    Set-VMFirmware -VMName $Nome -EnableSecureBoot Off
    Write-Host 'VM SEM TPM e SEM Secure Boot (teste do XML sem requisitos).'
} else {
    Set-VMKeyProtector -VMName $Nome -NewLocalKeyProtector
    Enable-VMTPM    -VMName $Nome
    Set-VMFirmware  -VMName $Nome -EnableSecureBoot On -SecureBootTemplate MicrosoftWindows
}

# --- 3. Rede desconectada (= cabo fora) ---
Get-VMNetworkAdapter -VMName $Nome | Disconnect-VMNetworkAdapter

# DVD 1 = Windows (boot), DVD 2 = XML
$dvdWin = Add-VMDvdDrive -VMName $Nome -Path $IsoWindows -Passthru
Add-VMDvdDrive -VMName $Nome -Path $isoXml
Set-VMFirmware -VMName $Nome -FirstBootDevice $dvdWin

Write-Host ''
Write-Host "VM '$Nome' criada em $pasta"
Write-Host 'Proximo passo: abra o Gerenciador do Hyper-V, clique duas vezes na VM, clique em Iniciar'
Write-Host 'e APERTE QUALQUER TECLA assim que aparecer "Press any key to boot from CD or DVD".'
