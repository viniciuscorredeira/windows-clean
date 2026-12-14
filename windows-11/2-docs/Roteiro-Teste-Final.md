# Roteiro de Teste Final

| Campo | Valor |
|---|---|
| Documento | QA-AUTOUNATTEND-002 |
| Artefato testado | `autounattend-oficial.xml` (o SHA-256 deve ser igual ao da `Especificacao-Funcional.md`). **Na VM, não clique** no atalho "Ativar o Windows + Office". |
| Ambiente | Hyper-V, VM "Teste-XML" recriada do zero |
| Ferramentas | `bancada\windows-11\autounattend.xml` (cópia idêntica do artefato) e `bancada\windows-11\verificar10.iso` (88 verificações) |
| Referência | Os IDs (F-xxx) são os da `Especificacao-Funcional.md` |

**Como usar:** siga as fases em ordem e marque cada item. Se algo sair diferente do esperado, pare e anote a fase, o ID, o que apareceu e, se possível, tire um print.

Rode os comandos marcados **[Host]** no PowerShell do seu PC e os marcados **[VM]** dentro da máquina virtual, sempre **como Administrador**.

---

## Fase 0: Recriar a VM

**[Host]** Confira que o XML de teste é o artefato documentado. A resposta deve ser `True`:

```powershell
(Get-FileHash "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\autounattend.xml").Hash -eq (Get-FileHash "$env:USERPROFILE\Documents\Projetos\windows-clean\windows-11\1-pendrive\autounattend-oficial.xml").Hash
```

**[Host]** Apague a VM anterior (feche antes a janela de conexão dela):

```powershell
Stop-VM -Name Teste-XML -TurnOff -Force -ErrorAction SilentlyContinue
```

```powershell
Remove-VM -Name Teste-XML -Force
```

```powershell
Remove-Item "$env:PUBLIC\Documents\Hyper-V\Teste-XML" -Recurse -Force
```

**[Host]** Crie a VM nova:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\CriarVM-Teste.ps1" -IsoWindows "$env:USERPROFILE\Downloads\Windows11_Client_x64_en-us_26300_9457.iso"
```

- [ ] O script terminou com "VM 'Teste-XML' criada", sem erro.

---

## Fase 1: Instalação (cabo desconectado)

Inicie a VM e aperte uma tecla em "Press any key to boot from CD or DVD".

| OK | ID | Verificação | Esperado |
|---|---|---|---|
| [ ] | F-001 | Telas de idioma, edição, licença e tipo de instalação | Não aparecem |
| [ ] | F-002 | Tela de discos | Aparece e pede para escolher o disco |
| [ ] | F-004 | Nome do computador | Pede o nome do PC |
| [ ] | F-008 / F-010 | Tela "Who's going to use this device?" | Pede o nome da conta, sem tela de conta Microsoft |
| [ ] | F-012 | Senha em branco + Next | Aceita sem perguntas de segurança |
| [ ] | — | Login automático | Entra sozinho na área de trabalho |

---

## Fase 2: Primeiro logon, ainda sem internet

| OK | ID | Verificação | Esperado |
|---|---|---|---|
| [ ] | F-152 | Painel "Configurando seu PC" | Abre sozinho, com **duas** etapas (Visual C++ e DirectX; Microsoft Office), e pede o cabo |
| [ ] | F-160 / F-161 | Área de trabalho | Atalhos "Progresso da instalação", "Instalar Português (Brasil)" e "Instalar WSL + Ubuntu" |
| [ ] | F-042 | Área de trabalho | Sem ícone do Edge |
| [ ] | F-044 | Área de trabalho | Papel de parede "Kame House" (não o padrão azul do Windows) |
| [ ] | F-031 / F-032 / F-033 | Barra de tarefas | À esquerda, sem caixa de pesquisa, sem botão Visão de Tarefas |
| [ ] | F-035 | Ícones fixados na barra | Só Explorador e Edge |
| [ ] | F-036 | Menu Iniciar | Sem atalhos fixados de fábrica |
| [ ] | **F-043** | Menu Iniciar, ao lado do botão Ligar | Botões **Explorador de Arquivos** e **Configurações** |
| [ ] | F-054 | Botão direito na área de trabalho | Menu clássico, sem "Mostrar mais opções" |
| [ ] | F-055 | Abrir o Explorador (Win+E) | Abre em "Este Computador" |
| [ ] | F-057 | Copiar dois textos e apertar Win+V | Mostra o histórico |
| [ ] | F-025 | Tela de bloqueio (Win+L) e login | Num Lock ligado |
| [ ] | F-053 | `sudo whoami` no terminal | Pede confirmação e responde na mesma janela |
| [ ] | F-092 | Configurações → Sistema → Energia | Tela desliga em 10 min; suspensão "Nunca" |
| [ ] | F-079 | Apertar Shift 5 vezes | Nada acontece |

**[Host]** Coloque o ISO do verificador no DVD da VM:

```powershell
Get-VMDvdDrive -VMName Teste-XML | Where-Object { $_.Path -like '*autounattend.iso' -or $_.Path -like '*verificar*.iso' } | Set-VMDvdDrive -Path "$env:USERPROFILE\Documents\Projetos\windows-clean\bancada\windows-11\verificar10.iso"
```

**[VM]** Rode o verificador:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "$((Get-Volume -FileSystemLabel VERIFICAR).DriveLetter):\Verificar.ps1"
```

- [ ] **Esperado:** tudo OK, menos "DNS do Google IPv4 + IPv6" e "DNS criptografado - DoH". Essas duas só passam depois da internet.

---

## Fase 3: Internet e rotina pós-internet

**[Host]** Ligue o cabo da VM:

```powershell
Connect-VMNetworkAdapter -VMName Teste-XML -SwitchName 'Default Switch'
```

| OK | ID | Verificação | Esperado |
|---|---|---|---|
| [ ] | F-151 | Painel | Percebe a internet em segundos e começa |
| [ ] | F-153 | Visual C++ e DirectX | [OK] |
| [ ] | F-154 | Microsoft Office | [OK]; a janela do instalador aparece |
| [ ] | F-152 | Fim do painel | Resumo sem falhas e a opção **[R] Reiniciar** |

Aperte **[R]** e anote quais apps do Office aparecem no Menu Iniciar e se o OneDrive voltou.

---

## Fase 4: Verificação final

**[VM]** Depois de reiniciar, rode o verificador de novo, com o mesmo comando da Fase 2.

- [ ] **Esperado:** as **88 verificações** OK, menos **"Tarefa PosFormatacao registrada"**. Essa falha é correta, porque a tarefa se apaga sozinha ao concluir (F-158).
- [ ] O bloco "itens extras (opções do gerador)" sai todo OK: fuso, localização, scripts, caminhos longos, NTFS, Inicialização rápida, Restauração do sistema, criptografia, WPBT, Edge, Windows Update, mouse, Teclas de Aderência, ocultos, Visão de Tarefas e pesquisa.

**[VM]** Prova de que o DNS está criptografado (F-101):

```powershell
Clear-DnsClientCache; Resolve-DnsName microsoft.com -DnsOnly | Out-Null; Get-NetTCPConnection -RemotePort 443 -ErrorAction SilentlyContinue | Where-Object RemoteAddress -in '8.8.8.8','8.8.4.4','2001:4860:4860::8888','2001:4860:4860::8844' | Format-Table RemoteAddress, RemotePort, State -AutoSize
```

- [ ] Aparece pelo menos uma conexão com o Google na porta **443**.

| OK | ID | Verificação manual | Esperado |
|---|---|---|---|
| [ ] | F-124 | Menu Iniciar: digitar "clima" | Sem resultados da web |
| [ ] | F-126 | Abrir o Edge | Sem assistente de boas-vindas |
| [ ] | F-021 | Relógio da barra | Data no formato dd/mm/aaaa |

---

## Fase 5: Instaladores opcionais (opcional)

| OK | ID | Verificação | Esperado |
|---|---|---|---|
| [ ] | F-161 | "Instalar WSL + Ubuntu": clique, reinicie, clique de novo | Ubuntu em WSL 2 (`wsl -l -v`) e o atalho some |
| [ ] | F-160 | "Instalar Português (Brasil)" (15 a 40 min) | Pacote instalado, teclados US + ABNT2 mantidos, o atalho some |

---

## Registro do resultado

| Fase | Resultado (Aprovado / Reprovado) | Observações |
|---|---|---|
| 0. Recriar a VM | | |
| 1. Instalação | | |
| 2. Primeiro logon | | |
| 3. Pós-internet | | |
| 4. Verificação final | | |
| 5. Opcionais | | |

**Critério de aprovação:** fases 0 a 4 aprovadas. Com isso, os itens da especificação marcados "XML" e o F-043 passam a ter validação em VM.
