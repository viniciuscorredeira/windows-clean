# CLAUDE.md: contexto para agentes de IA

Leia isto antes de mexer no projeto. O [README.md](README.md) é a versão para o usuário.

## O que é

Arquivo de resposta `autounattend.xml` que instala e configura o **Windows 11 Pro sem intervenção** num PC pessoal de **programação + jogos**. O XML é **genérico, sem depender de hardware** (vale para qualquer CPU/GPU); por decisão do usuário, **não registrar dados do PC dele** (modelo de CPU, GPU, placas, monitores) em documentos nem na memória. Prioridades: baixa latência, pouco em segundo plano, privacidade. A base vem do gerador **https://schneegans.de/windows/unattend-generator/**; os ajustes próprios entram como scripts embutidos. O usuário fala **português do Brasil** e prefere explicações simples e diretas.

## Estrutura

```
1-pendrive/   SÓ o XML oficial: autounattend-oficial.xml (o antigo com-atalho; nunca editar à mão)
2-docs/       Especificacao-Funcional.md (fonte da verdade: F-xxx, hashes, histórico),
              Funcionalidades-oficial.md, Guia-Formatacao.md, Roteiro-Teste-Final.md
3-fontes/     PosInternet.ps1, Progresso.ps1, Energia.cmd, Sistema-Extra.cmd, UsuarioPadrao-Extra.cmd,
              PrimeiroLogon-Extra.ps1, CadaUsuario-Extra.ps1 (UserOnce; embutidos no XML pelo build; os -Extra entram por marcador),
              LimparTemp.ps1 (limpeza diária 14:00; vai em base64 no PrimeiroLogon-Extra, marcador LIMPAR_TEMP_BASE64)
4-gerador/    build.ps1, papel-de-parede-com-atalho.ps1, assets/PapelDeParede.jpg,
              base/base-gerada.xml (saída do build, SEM o atalho; intermediário, não vai ao pendrive),
              q3.txt e firstlogon.ps1 (gerados pelo build; não editar)
5-testes/     Verificar.ps1 (88 verificações, roda na VM/PC instalado), CriarVM-Teste.ps1 (Hyper-V),
              TesteDns.ps1, mocktest3.ps1 (roda o PosInternet com ações externas simuladas)
9-legado/     versões antigas; não usar nem atualizar (xmls-fora-de-uso/ tem a variante sem requisitos)
```

## O XML oficial (decisão do usuário, 10/12/2026)

**Só existe um XML de uso: `1-pendrive\autounattend-oficial.xml`.** Quando o usuário diz "o principal" ou "o oficial", é ele. Até 10/12/2026 se chamava `autounattend-dev-games-com-atalho-windows-office.xml` ("com-atalho"); a troca de nome evitou uma confusão real entre "principal" (base do build) e "com-atalho". Não falar mais em "com-atalho" com o usuário.

| Arquivo | O que é |
|---|---|
| `1-pendrive\autounattend-oficial.xml` | **O oficial.** Formato de uma **versão antiga do gerador** (elementos `gen:File`, UTF-8 sem BOM) + bloco manual no primeiro logon que cria o atalho "Ativar o Windows + Office" (baixa e executa get.activated.win, com confirmação S/N). **Não dá para gerar de novo** sem mudar o resto do arquivo: recebe as mudanças da base (passo 4 abaixo). |
| `4-gerador\base\base-gerada.xml` | Saída do `build.ps1`: tudo do oficial **menos** o atalho. Serve de referência para levar mudanças ao oficial. |
| `9-legado\xmls-fora-de-uso\autounattend-dev-games-sem-requisitos.xml` | Variante sem TPM/Secure Boot, fora de uso (o usuário quer consolidar só o Windows 11 oficial; um projeto Windows 10 é para o futuro). |

As configurações do gerador são idênticas na base e no oficial; a lista completa está em `4-gerador\build.ps1` (`$q`). O usuário quer evolução contínua: mais otimização sem perder funções necessárias.

## Fluxos de trabalho

**Mudar uma opção do gerador ou um script embutido**
1. Editar `4-gerador\build.ps1` (opções `$q`, scripts `$sistema`, `$defaultUser`, `$taskbar`, `$rm`) ou o arquivo em `3-fontes\`.
2. Guardar a base atual (`base-gerada.xml`) e rodar `.\build.ps1 -Out <pasta temporária>\nova.xml`.
3. Comparar base antiga × nova (`diff`): só pode mudar o que se pretendia. Então substituir `4-gerador\base\base-gerada.xml`.
4. Levar para o oficial: `diff -u` (base antiga → nova, ambas em LF) aplicado com `patch` no oficial convertido de `gen:File` para `File` e de volta; os trechos rejeitados (cabeçalho e renome de arquivo vizinho ao bloco do atalho) vão à mão. Conferir que o script do atalho ficou idêntico, que os arquivos embutidos são iguais aos da base e simular a extração. Guardar a versão anterior em `9-legado\revisao-N`.
5. Atualizar `Verificar.ps1` (nova verificação), `Especificacao-Funcional.md` (F-xxx, tamanho e SHA-256 do oficial e da base, histórico de revisões, pendências) e, se for o caso, o `Roteiro-Teste-Final.md` e o `Funcionalidades-oficial.md`.

**Trocar o papel de parede:** substituir `4-gerador\assets\PapelDeParede.jpg` (JPG) e rodar o build. Para o oficial, o script `papel-de-parede-com-atalho.ps1` só funciona num arquivo **sem** papel de parede; hoje ele já tem, então seria preciso trocar o base64 do `GetWallpaper.ps1` diretamente. Atualizar o tamanho em `Verificar.ps1` (confere 265407 bytes) e na F-044.

## Armadilhas conhecidas

- **Limite do site:** o gerador só aceita GET; acima de ~64 KB de consulta responde **HTTP 414**. A consulta atual tem ~63 KB, quase no limite. Conteúdo grande vai como marcador e é trocado depois do download (fim do `build.ps1`): o papel de parede (`PAPEL_DE_PAREDE_BASE64`) e os scripts `*-Extra` de `3-fontes` (linhas `rem MARCADOR_...`/`# MARCADOR_...`). **Ajuste novo de registro/serviço/tarefa vai num `*-Extra`, não na consulta.** PowerShell não diferencia maiúsculas: `$s` e `$S` são a mesma variável. Os `*-Extra` precisam ser ASCII puro.
- `[Uri]::EscapeDataString` do .NET Framework recusa textos acima de ~65 mil caracteres: o `build.ps1` escapa em pedaços.
- **Codificação:** a base do build é **ASCII puro, sem BOM**. O oficial tem acentos: **UTF-8 sem BOM**. Ler um com a codificação do outro corrompe acentos.
- O comentário no topo de cada XML contém a URL completa do gerador; ao procurar ou trocar texto, ele aparece como segunda ocorrência (escapada).
- O build sobrescreve `4-gerador\q3.txt` mesmo quando o download falha.
- Windows PowerShell 5.1: `$PSScriptRoot` não está disponível dentro do bloco `param`; calcule caminhos depois dele.
- `bancada\windows-11` (na raiz do windows-clean, fora do GitHub) é a bancada usada pela VM; o roteiro aponta para ela (hoje com o oficial como `autounattend.xml` e a `verificar10.iso`). A cópia antiga dela está em `9-legado\`.

## Validação

- Sempre gerar primeiro numa pasta temporária, comparar com o artefato atual e só então substituir.
- Conferências estáticas: XML bem formado, sem BOM, codificação correta, scripts embutidos sem erro de sintaxe (`[Management.Automation.Language.Parser]::ParseInput`), arquivos embutidos idênticos às fontes.
- Teste real: VM Hyper-V via `5-testes\CriarVM-Teste.ps1` seguindo `2-docs\Roteiro-Teste-Final.md`. Nunca rodar no PC do usuário scripts que mudam o sistema (ex.: `SetWallpaper.ps1`) sem pedir.

## Decisões já tomadas (não reabrir sem o usuário pedir)

- Windows em inglês com formato e teclado brasileiros; pt-BR e WSL são atalhos opcionais.
- Disco escolhido à mão; conta local escolhida na instalação, senha opcional.
- Restauração do Sistema continua **desligada** (F-133): a proposta de religar com limite de 8 GB foi recusada pelo usuário em 10/12/2026.
- Itens excluídos de propósito (placebos de latência, Nagle, desligar Spectre etc.) estão na seção 6 da especificação.
- Drivers (vídeo, chipset) ficam fora do XML: são passos manuais no guia (driver de vídeo completo do site oficial do fabricante, instalação personalizada).

## Pendências

Projeto **finalizado** em 10/12/2026 (revisão 9, Edge otimizado, aprovada em VM). Revisão 10 (14/12/2026): uBlock Origin Lite no lugar do uBlock Origin; teste em VM pendente. A versão para Windows 10 Pro 22H2 é o projeto irmão `..\windows-10` (com o próprio CLAUDE.md).

- L-12: testar a revisão 10 em VM: o uBlock Origin Lite tem que aparecer em `edge://extensions`.
- L-05: variante sem requisitos fora de uso (teste em VM suspenso).
