# CLAUDE.md: contexto para agentes de IA

Leia isto antes de mexer no projeto. O [README.md](README.md) é a versão para o usuário.

## O que é

Arquivo de resposta `autounattend.xml` que instala e configura o **Windows 10 Pro 22H2 sem intervenção** num PC de **programação + jogos**. É o projeto irmão de `..\windows-11` (finalizado e aprovado em VM na revisão 7, em 10/12/2026), de onde veio tudo: gerador, scripts, testes. O XML é **genérico, sem depender de hardware**; por decisão do usuário, **não registrar dados do PC dele** (modelo de CPU, GPU, placas, monitores, nome da conta ou do computador) em documentos nem na memória. Prioridades: baixa latência, pouco em segundo plano, privacidade. Base: o gerador **https://schneegans.de/windows/unattend-generator/**. O usuário fala **português do Brasil** e prefere explicações simples e diretas.

**Aviso de suporte:** o Windows 10 Pro 22H2 não recebe mais atualizações de segurança (fim do suporte em 14/10/2025; ESU doméstico até 13/10/2026). O usuário escolheu essa edição mesmo assim (10/12/2026), em vez do IoT Enterprise LTSC 2021.

## Estrutura

```
1-pendrive/   autounattend-oficial.xml (o oficial; cópia do que o build gera)
2-docs/       Especificacao-Funcional.md (fonte da verdade: diferenças W10-F, hashes, teste em VM, histórico),
              Guia-Formatacao.md, Roteiro-Teste-Final.md
3-fontes/     os mesmos scripts do Windows 11, adaptados (cabeçalho "Windows 10 Pro 22H2; base: Windows 11 revisao 7")
4-gerador/    build.ps1, assets/PapelDeParede.jpg, base/base-gerada.xml, q3.txt (gerado)
5-testes/     Verificar.ps1 (87 verificações, adaptado ao Windows 10; as próprias do 10 começam com "Win10:"),
              CriarVM-Teste.ps1, mocktest3.ps1 (o TesteDns.ps1 do 11 saiu: testava DoH, que o Windows 10 não tem)
9-legado/     versões antigas
```

## Diferença principal para o projeto do Windows 11

Aqui **o XML gerado pelo build já é o oficial**: o atalho "Ativar o Windows + Office" vem no `PrimeiroLogon-Extra.ps1` (item 5), e não colado à mão. Não há formato antigo (`gen:File`) nem patch: o fluxo é
1. editar `4-gerador\build.ps1` ou `3-fontes\`;
2. `.\build.ps1 -Out <temp>\novo.xml`;
3. comparar com `4-gerador\base\base-gerada.xml` (só pode mudar o que se pretendia) e validar (XML bem formado, sem BOM, só ASCII, 0 erros de sintaxe nos .ps1 embutidos, extras iguais às fontes, base64 do LimparTemp igual);
4. copiar para `base\base-gerada.xml` **e** `1-pendrive\autounattend-oficial.xml`.

## O que mudou em relação ao Windows 11 (revisão 1, 10/12/2026)

- **Gerador:** sem `LeftTaskbar`, `ShowEndTask`, `DisableWidgets`, `ClassicContextMenu` e pastas do Iniciar (só Windows 11). `StartTilesMode=Empty` (blocos do Iniciar do Windows 10). `StartPinsMode=Default` é **obrigatório** na consulta (sem ele o site responde 301 para o formulário), mas é ignorado no Windows 10. Sem `-SemRequisitos` (o Windows 10 não pede TPM).
- **Sistema (build e Sistema-Extra):** tirados Sudo, Widgets (Dsh), WindowsAI/Recall, Paint, Bloco de Notas com IA, `HideRecommendedSection`, `ShowOrHideMostUsedApps` e `RunAsPPL=2` (o valor 2 não existe no Windows 10; o 1 grava variável UEFI difícil de desfazer, então ficou de fora até o usuário decidir). Novos: sem "Notícias e interesses" (`Windows Feeds\EnableFeeds=0`), sem "Reunir agora", e o Windows Update preso no Windows 10 22H2 (`TargetReleaseVersion`), sem convite para o Windows 11.
- **Perfil padrão:** novos `Start_TrackProgs=0` (sem "Mais usados"), sem botão da Cortana e de Pessoas.
- **CadaUsuario:** sem a chave da Galeria (só Windows 11).
- **PosInternet:** o Windows 10 não tem DNS criptografado (DoH) no sistema; fica o DNS comum do Google.

## Armadilhas (as mesmas do Windows 11)

- O gerador só aceita GET; acima de ~64 KB de consulta responde HTTP 414 (a consulta atual tem ~61,5 KB). Conteúdo grande vai por marcador, trocado depois do download. Ajuste novo de registro/serviço/tarefa vai num `*-Extra`, que precisa ser **ASCII puro**.
- PowerShell não diferencia maiúsculas: `$s` e `$S` são a mesma variável.
- O build sobrescreve `4-gerador\q3.txt` mesmo quando o download falha.
- Nunca rodar no PC do usuário scripts que mudam o sistema sem pedir.

## Pendências

Projeto **finalizado** em 10/12/2026 (revisão 3, Edge otimizado, aprovada em VM). Revisão 4 (14/12/2026): uBlock Origin Lite no lugar do uBlock Origin; teste em VM pendente (W10-08, com a `verificar10-r4.iso`). Itens abaixo são histórico; seguem em aberto a W10-08 e a W10-05, à espera de decisão do usuário.

- W10-01 (feito em 10/12/2026): `Verificar.ps1` adaptado. Saíram barra à esquerda, Finalizar tarefa, DoH, menu clássico, pastas do Iniciar, Widgets, Recall/Paint/Bloco de Notas, `HideRecommendedSection`, `RunAsPPL`, Galeria e sudo; entraram 6 "Win10:" (Notícias/Reunir, Cortana/Pessoas, Iniciar sem blocos, Update preso no 22H2, build 19045, atalho Ativar) e a de "Mais usados" passou a olhar `Start_TrackProgs`.
- W10-02 (aprovado em 10/12/2026): VM `Teste-W10` (o nome `Teste-XML` ficou preso no Hyper-V depois de apagar a VM do 11; reiniciar o PC limpa), ISO oficial da Microsoft em inglês (Media Creation Tool, `Windows.iso`). Sem internet: 81 de 82 OK, só o DNS (esperado). Depois da rotina pós-internet: 81 de 82 OK, só "Tarefa PosFormatacao registrada" (esperado, como no 11). O painel e a tarefa com `conhost --headless` funcionaram no Windows 10.
- Como foi testado (W10-02): precisa de uma ISO do Windows 10 22H2 em inglês, da Microsoft). Bancada: `bancada\windows-10` (na raiz do windows-clean, fora do GitHub) com `autounattend.xml` = oficial, `CriarVM-Teste.ps1`, `Verificar.ps1` e `verificar10.iso` (rótulo VERIFICAR). Esperado: falhar só "Tarefa PosFormatacao registrada" (como no 11) antes/depois da rotina pós-internet conforme a fase.
- W10-03 (aprovado em 10/12/2026): o atalho "Instalar Português (Brasil)" (`Install-Language`) funcionou na VM do Windows 10. O `conhost --headless` foi confirmado no W10-02.
- W10-04 (feito em 10/12/2026): documentação em `2-docs\`. A cada mudança, atualizar a especificação (tamanho e SHA-256, W10-F, histórico).
- W10-06 (aprovado em 10/12/2026): revisão 2 testada em VM (`bancada\windows-10`, `verificar10-r2.iso`): janela do nome em português, aviso do Office no atalho Ativar, painel sem congelar ao clicar, sugestões do Edge.
- W10-07 (aprovado em 10/12/2026): revisão 3 (Edge otimizado, igual à revisão 9 do Windows 11) testada em VM com a `verificar10-r3.iso`: tudo funcionando.
- W10-05: proteção do LSA (`RunAsPPL=1`, com trava UEFI) fica fora até o usuário decidir.
