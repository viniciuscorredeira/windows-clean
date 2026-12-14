# Especificação funcional: autounattend-oficial.xml (Windows 10 Pro 22H2)

## 1. Identificação

| Campo | Valor |
|---|---|
| Artefato | `1-pendrive\autounattend-oficial.xml` |
| Sistema | Windows 10 Pro 22H2 (build 19045), x64, instalação em inglês (en-US) com formato e teclado brasileiros |
| Tamanho | 543.835 bytes |
| SHA-256 | `978A5E8ED9C0FB8BF910ECA597FFF15D923BC6B47B3F1ED749642AB86C29CAD0` |
| Base do build | `4-gerador\base\base-gerada.xml`: **idêntica** ao oficial (mesmo tamanho e hash) |
| Codificação | ASCII puro, sem BOM, CRLF |
| Origem | gerador https://schneegans.de/windows/unattend-generator/ via `4-gerador\build.ps1` + scripts de `3-fontes` |
| Situação | **Aprovado para uso** (revisão 3 aprovada em VM em 10/12/2026; revisão 4, troca para o uBlock Origin Lite, com teste em VM pendente: W10-08) |

## 2. Relação com o projeto do Windows 11

Este projeto foi criado em 10/12/2026 a partir do `windows-11`, revisão 7 (aprovada em VM no mesmo dia). **Toda funcionalidade F-xxx da especificação do Windows 11 vale aqui**, com as exceções da seção 3. Os IDs próprios deste projeto usam o prefixo **W10-F**.

Diferença de processo: aqui o XML gerado pelo build **já é o oficial**. O atalho "Ativar o Windows + Office", que no Windows 11 foi colado à mão num XML de formato antigo, vem do `3-fontes\PrimeiroLogon-Extra.ps1` (item 5).

## 3. Diferenças funcionais

### 3.1 Funcionalidades do Windows 11 que não entram

| Item do Windows 11 | Motivo |
|---|---|
| Barra de tarefas à esquerda (`LeftTaskbar`) | Só existe no Windows 11 |
| "Finalizar tarefa" na barra (`ShowEndTask`) | Só existe no Windows 11 |
| Widgets (`DisableWidgets`, políticas `Dsh`) | No Windows 10 o equivalente é "Notícias e interesses" (W10-F04) |
| Menu de contexto clássico (`ClassicContextMenu`) | O Windows 10 já usa o menu clássico |
| Pastas Explorador/Configurações no Iniciar (`StartFolders*`) | O gerador avisa que não tem efeito no Windows 10 |
| Pins do Iniciar vazios (`StartPinsMode=Empty`) | Substituído por `StartTilesMode=Empty` (W10-F02). `StartPinsMode=Default` continua na consulta porque o site exige o campo |
| `sudo` do Windows | Só existe no Windows 11 24H2+ |
| Recall/Click to Do, IA do Paint e do Bloco de Notas | Só existem no Windows 11 |
| `HideRecommendedSection`, `ShowOrHideMostUsedApps` | Políticas do Iniciar do Windows 11 |
| Galeria fora do Explorador | A Galeria só existe no Windows 11 |
| Proteção do LSA (`RunAsPPL=2`) | O valor 2 (sem trava UEFI) não existe no Windows 10; o valor 1 grava trava no firmware, difícil de desfazer. Fora até o usuário decidir |
| DNS criptografado (DoH) do sistema | O Windows 10 22H2 não tem DoH no sistema; fica o DNS comum do Google (W10-F07) |
| Variante sem requisitos (`-SemRequisitos`) | O Windows 10 não exige TPM nem Secure Boot |

### 3.2 Funcionalidades próprias do Windows 10

| ID | Funcionalidade | Como | Validação |
|---|---|---|---|
| W10-F01 | Edição e versão | Chave genérica do Pro do gerador; mídia oficial en-US | VM-A: build 19045 |
| W10-F02 | Menu Iniciar sem blocos | `StartTilesMode=Empty` (gerador grava `LayoutModification.xml` vazio no perfil padrão) | VM-A |
| W10-F03 | Iniciar sem "Mais usados" | `Start_TrackProgs=0` no perfil padrão; "Adicionados recentemente" continua pela política `HideRecentlyAddedApps` | VM-A |
| W10-F04 | Barra sem "Notícias e interesses" e sem "Reunir agora" | Políticas `Windows Feeds\EnableFeeds=0` e `HideSCAMeetNow=1` | VM-A |
| W10-F05 | Barra sem botões da Cortana e de Pessoas | `ShowCortanaButton=0` e `People\PeopleBand=0` no perfil padrão | VM-A |
| W10-F06 | Windows Update preso no 22H2 | Políticas `TargetReleaseVersion=1`, `ProductVersion="Windows 10"`, `TargetReleaseVersionInfo=22H2` | VM-A |
| W10-F07 | DNS do Google sem DoH | `PosInternet.ps1` grava 8.8.8.8/8.8.4.4 e os IPv6 do Google em todas as placas físicas, sem os comandos de DoH | VM-A |
| W10-F08 | Atalho "Ativar o Windows + Office" | `PrimeiroLogon-Extra.ps1` item 5; script do atalho gravado em ASCII (sem acentos, para não aparecerem trocados no PowerShell 5.1) | VM-A: atalho e script existem (não foi clicado, de propósito) |
| W10-F09 | Apps do Windows 10 removidos | As mesmas opções do gerador; no 10 elas também tiram Paint 3D, Visualizador 3D, Skype, Portal de Realidade Mista e OneNote | VM-A |

| W10-F10 | Janela do nome do computador em português | Igual à F-191 do Windows 11 (o `build.ps1` troca os textos do `GetComputerName.ps1`) | VM-A (revisão 2) |
| W10-F11 | Atalho "Ativar" avisa se faltar o Office | Igual à F-192 do Windows 11, no `PrimeiroLogon-Extra.ps1` item 5 | VM-A (revisão 2) |
| W10-F12 | Edge com sugestões de pesquisa | Igual à F-193 do Windows 11: política recomendada `SearchSuggestEnabled=1` | VM-A (revisão 2) |
| W10-F13 | Painel de progresso não congela com clique | O `Progresso.ps1` desliga a "Edição Rápida" do console do Windows 10 (conhost) só na janela do painel. Com ela ligada, um clique na janela entra em modo de seleção e congela a tela (a instalação continuava; só o painel parava, como visto pelo usuário). No Windows 11 o painel abre no Terminal, que não tem esse problema | VM-A (revisão 2) |

| W10-F14 | Edge otimizado | Igual às F-200 a F-205 do Windows 11 (revisão 9): 76 políticas travadas (sem IA, desempenho, sem recursos desnecessários, login bloqueado, privacidade com diagnóstico 0), Google por `ManagedSearchEngines`, sugestões recomendadas, uBlock Origin Lite (desde a revisão 4; antes, o uBlock Origin clássico, que deixou de instalar por ser Manifest V2) e Fluent New Tab automáticas. Mesmo bloco no `Sistema-Extra.cmd` | VM-A (revisão 3) |

Legenda: **VM-A** = aprovado no teste em VM da seção 5; **XML** = conferido no arquivo, falta a VM.

## 4. Verificador

`5-testes\Verificar.ps1`: **87 verificações** (82 na revisão 1; a revisão 2 somou "Edge com sugestões de pesquisa" e "Atalho Ativar avisa se faltar o Office"; a revisão 3 somou "Edge otimizado", "Google como buscador" e "uBlock Origin e Fluent New Tab", que na revisão 4 virou "uBlock Origin Lite e Fluent New Tab"). Em relação às 83 do Windows 11:
- saíram barra à esquerda, Finalizar tarefa, DoH, menu clássico, pastas do Iniciar, Galeria e sudo; a lista de políticas perdeu as 2 de Widgets (22 itens) e o pacote A perdeu Recall/Click to Do, Paint, Bloco de Notas, `HideRecommendedSection` e `RunAsPPL` (16 itens);
- entraram 6 verificações "Win10:" (W10-F02, F04, F05, F06, build 19045, F08);
- "Iniciar sem Mais usados/Recentes" passou a olhar `Start_TrackProgs`;
- a lista de apps removidos ganhou os do Windows 10.

O `TesteDns.ps1` do Windows 11 não foi trazido: ele testa DoH.

## 5. Teste em máquina virtual (10/12/2026)

Artefato: revisão 1 (SHA-256 `930A4FC2...046870DACD`), em VM nova `Teste-W10` (geração 2, TPM e Secure Boot ligados), mídia oficial da Microsoft em inglês, com a `verificar10.iso`. Roteiro: [Roteiro-Teste-Final.md](Roteiro-Teste-Final.md).

| Fase | Resultado |
|---|---|
| 1. Instalação | Aprovado (só disco, nome do PC e conta foram respondidos) |
| 2. Primeiro logon sem internet | Aprovado: 81 de 82 OK; só "DNS do Google" falhou (esperado) |
| 3. Internet e rotina pós-internet | Aprovado: o painel e a tarefa com `conhost --headless` funcionaram no Windows 10 |
| 4. Verificação final | Aprovado: 81 de 82 OK; só "Tarefa PosFormatacao registrada" falhou (esperado: a tarefa se apaga ao terminar) |
| Extra: atalho "Instalar Português (Brasil)" | Aprovado: `Install-Language` funcionou no Windows 10 |

Não exercitados: o atalho "Ativar o Windows + Office" (de propósito), o atalho do WSL e os ajustes manuais de latência.

### 5.1 Teste da revisão 2 (10/12/2026)

Artefato: revisão 2 (SHA-256 `F8EB4DA2...ADB200C8`), em VM nova `Teste-W10`, com a `verificar10-r2.iso` (84 verificações). Resultado relatado pelo usuário: tudo funcionando. Conferidos: janela do nome do computador em português (inclusive a mensagem de nome inválido), aviso do Office no atalho Ativar antes de o Office existir (respondido N), painel de progresso continuando a atualizar depois de clicar dentro dele, sugestões de pesquisa no Edge e o verificador nas duas fases.

## 6. Pendências

| ID | Item | Situação |
|---|---|---|
| W10-01 | Adaptar o verificador | **Resolvido** (seção 4) |
| W10-02 | Teste em VM | **Resolvido** (seção 5) |
| W10-03 | Atalho de Português e `conhost --headless` no Windows 10 | **Resolvido** (seção 5) |
| W10-04 | Documentação | **Resolvido** (este documento, o guia e o roteiro) |
| W10-06 | Revisão 2 (W10-F10 a W10-F13) | **Resolvido:** aprovado no teste em VM de 10/12/2026 (seção 5.1). |
| W10-07 | Revisão 3: Edge otimizado (W10-F14) | **Resolvida em 10/12/2026:** testada pelo usuário em VM; tudo funcionando. |
| W10-08 | Revisão 4: uBlock Origin Lite no lugar do uBlock Origin (W10-F14) | **Parcial:** o usuário viu em 14/12/2026 que o uBlock Origin não instalava (só a Fluent New Tab). No mesmo dia, no Windows 10 real dele, o mesmo valor de `ExtensionInstallForcelist` da revisão 4 instalou o uBlock Origin Lite sozinho. Falta só a instalação completa em VM. |
| W10-05 | Proteção do LSA no Windows 10 (`RunAsPPL=1`, com trava UEFI) | Aberto, decisão do usuário |

## 7. Histórico

| Data | Mudança |
|---|---|
| 10/12/2026 | Revisão 1: projeto criado a partir do Windows 11 revisão 7; opções e scripts adaptados (seção 3); verificador com 82 verificações. |
| 10/12/2026 | Revisão 1 aprovada em VM (seção 5); documentação escrita. |
| 10/12/2026 | Revisão 2: correções pedidas pelo usuário (W10-F10 a W10-F13). Verificador com 84 verificações. Revisão 1 guardada em `9-legado\revisao-1`. Teste em VM pendente (W10-06). |
| 10/12/2026 | Revisão 2 aprovada em VM (seção 5.1); W10-06 resolvida. |
| 10/12/2026 | Revisão 3: Edge otimizado (W10-F14), igual à revisão 9 do Windows 11. Verificador com 87 verificações. Revisão 2 guardada em `9-legado\revisao-2`. Teste em VM pendente (W10-07). |
| 10/12/2026 | Revisão 3 aprovada em VM pelo usuário; W10-07 resolvida. |
| 14/12/2026 | Revisão 4: uBlock Origin Lite no lugar do uBlock Origin (igual à revisão 10 do Windows 11). Verificador continua com 87. Revisão 3 guardada em `9-legado\revisao-3`. Teste em VM pendente (W10-08). |
