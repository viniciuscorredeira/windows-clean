# Roteiro de teste em VM: Windows 10 Pro 22H2

Testa o `1-pendrive\autounattend-oficial.xml` numa VM Hyper-V antes de formatar o PC de verdade. Foi este roteiro que aprovou a revisão 1 em 10/12/2026.

## Preparação (uma vez)

- Hyper-V ligado no PC (PowerShell como Administrador: `Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All` e reiniciar).
- ISO do Windows 10 em inglês (en-US), pela Media Creation Tool ou pela página "Download Windows 10" da Microsoft. Em 10/12/2026 foi usada `Downloads\Windows.iso`.
- Bancada `bancada\windows-10` (na raiz do windows-clean, fora do GitHub) com:
  - `autounattend.xml` = cópia do `1-pendrive\autounattend-oficial.xml`;
  - `CriarVM-Teste.ps1` e `Verificar.ps1` (de `5-testes`);
  - `verificar10-r3.iso`: ISO com rótulo **VERIFICAR** contendo só o `Verificar.ps1` (87 verificações).

Depois de mudar o XML ou o verificador, copie de novo para a bancada e refaça a ISO do verificador (com nome novo se a antiga estiver presa numa VM).

## Fase 0: criar a VM

Todos os comandos no **seu PC**, PowerShell **como Administrador**.

Apague uma VM de teste anterior (apaga de vez):

```powershell
Stop-VM -Name Teste-W10 -TurnOff -Force -ErrorAction SilentlyContinue; Remove-VM -Name Teste-W10 -Force -ErrorAction SilentlyContinue; Remove-Item 'C:\Users\Public\Documents\Hyper-V\Teste-W10' -Recurse -Force -ErrorAction SilentlyContinue
```

Crie a VM:

```powershell
cd "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-10"; .\CriarVM-Teste.ps1 -IsoWindows "$env:USERPROFILE\Downloads\Windows.iso" -Nome Teste-W10
```

O nome `Teste-W10` evita conflito com a VM do Windows 11 (`Teste-XML`). Se o Hyper-V der "object was not found" ou "The file exists", sobrou registro ou disco de uma VM apagada: reinicie o PC e apague a pasta dela em `C:\Users\Public\Documents\Hyper-V`.

## Fase 1: instalação (sem internet)

1. Ligue a VM e aperte uma tecla em "Press any key to boot from CD".
2. Escolha o disco, digite o nome do PC e crie a conta (senha em branco). Se aparecer a tela de rede: "I don't have internet" → "Continue with limited setup".
3. Espere a área de trabalho. Confira de olho: papel de parede, barra só com Explorador e Edge (sem pesquisa, clima, Cortana), Iniciar sem blocos, atalho "Ativar o Windows + Office", painel de progresso aberto.

## Fase 2: verificador sem internet

No seu PC, troque o DVD do XML pela ISO do verificador:

```powershell
Get-VMDvdDrive -VMName Teste-W10 | Where-Object { $_.Path -like '*autounattend.iso' } | Set-VMDvdDrive -Path "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-10\verificar10-r3.iso"
```

Dentro da VM, PowerShell **como Administrador** (a letra pode ser D: ou E:):

```powershell
powershell -ep bypass -f E:\Verificar.ps1
```

**Esperado:** 86 de 87 OK; só falha "DNS do Google IPv4 + IPv6" (só é configurado depois da internet).

A área de transferência não funciona na sessão básica do Hyper-V: use Clipboard → Type clipboard text para digitar comandos, e tire print (Win+Shift+S) do resultado.

## Fase 3: internet e rotina pós-internet

No seu PC:

```powershell
Connect-VMNetworkAdapter -VMName Teste-W10 -SwitchName 'Default Switch'
```

O painel instala Visual C++, DirectX e Office. Quando terminar, aperte **[R]** para reiniciar. Não clique no atalho "Ativar".

## Fase 4: verificador final

Rode o verificador de novo, como na fase 2.

**Esperado:** 86 de 87 OK; só falha "Tarefa PosFormatacao registrada". Isso é bom: a rotina terminou e apagou a própria tarefa.

Extras (opcionais):
- Atalho "Instalar Português (Brasil)": deve instalar o pacote sem trocar o idioma.
- Limpeza diária: `Start-ScheduledTask LimpezaTemporarios; Start-Sleep 10; Get-Content C:\ProgramData\LimpezaTemp\Limpeza.log` deve gravar uma linha nova.

## Limpeza depois do teste

```powershell
Stop-VM -Name Teste-W10 -TurnOff -Force; Remove-VM -Name Teste-W10 -Force; Remove-Item 'C:\Users\Public\Documents\Hyper-V\Teste-W10' -Recurse -Force
```
