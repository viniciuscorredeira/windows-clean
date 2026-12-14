<div align="center">

# 🧼 Windows Clean

**Formate o PC e já saia com um Windows limpo, rápido e privado. Sem clicar em nada.**

Um arquivo `autounattend.xml` que instala e configura o **Windows 11 Pro** ou o **Windows 10 Pro** sozinho:<br>
sem bloat, sem IA, sem propaganda, com menos coisa em segundo plano e ajustes pensados para programar e jogar.

![Windows 11](https://img.shields.io/badge/Windows%2011-Pro-0078D4?logo=windows11&logoColor=white)
![Windows 10](https://img.shields.io/badge/Windows%2010-Pro%2022H2-0078D4?logo=windows&logoColor=white)
![Testado em VM](https://img.shields.io/badge/testado-em%20VM-2ea44f)
![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue)
![Idioma](https://img.shields.io/badge/docs-pt--BR-009c3b)

### [⬇️ Baixar para o pendrive](https://github.com/viniciuscorredeira/windows-clean/releases/latest) · [✨ Ver todas as funcionalidades](FUNCIONALIDADES.md)

</div>

---

## 📑 Sumário

- [O que é](#-o-que-é)
- [Destaques](#-destaques)
- [Escolha a sua versão](#-escolha-a-sua-versão)
- [Como usar (passo a passo)](#-como-usar-passo-a-passo)
- [O que acontece durante a instalação](#-o-que-acontece-durante-a-instalação)
- [Atalhos que aparecem na área de trabalho](#atalhos)
- [Avisos importantes](#avisos-importantes)
- [Perguntas frequentes](#-perguntas-frequentes)
- [Estrutura do repositório](#estrutura)
- [Para quem quer modificar](#modificar)
- [Créditos e licença](#-créditos-e-licença)

---

## 💡 O que é

Quando o instalador do Windows encontra um arquivo chamado `autounattend.xml` na raiz do pendrive, ele segue as respostas desse arquivo em vez de perguntar tudo para você. O **Windows Clean** é um desses arquivos, montado com cuidado:

- 🧭 **Você só escolhe o disco, o nome do PC e a sua conta.** O resto é automático.
- 🧹 **Sai limpo da instalação:** sem Copilot, Xbox, Teams, OneDrive, notícias, widgets, sugestões e propaganda.
- ⚙️ **Sai configurado:** tema escuro, teclados US + ABNT2, horário de Brasília, plano de energia máximo, Edge otimizado.
- 📦 **Termina sozinho:** ao ligar a internet, um painel instala Visual C++, DirectX e o Office básico.
- 🔁 **É genérico:** não depende de marca de processador, placa de vídeo ou placa-mãe.
- 🧪 **É testado:** cada versão passou por instalação completa em máquina virtual, com um verificador automático de quase 90 itens.

## 🌟 Destaques

| | |
|---|---|
| 🎮 **Jogos** | Modo de Jogo, agendamento de GPU por hardware, VRR em janela, mouse sem aceleração, Integridade da Memória desligada, USB e PCIe sem economia de energia, sem Game DVR. |
| 👨‍💻 **Programação** | Modo de desenvolvedor, caminhos longos, `sudo` (Windows 11), PowerShell liberado, `ssh-agent` ligado para o Git, NTFS mais rápido para `node_modules`, WSL + Ubuntu em dois cliques. |
| 🔒 **Privacidade** | Telemetria no mínimo, sem ID de anúncio, sem histórico de atividades, sem Bing no Iniciar, sem coleta de escrita e voz, DNS do Google criptografado (Windows 11). |
| 🌐 **Edge pronto para uso** | Sem IA, Google como buscador, leve, sem propaganda, com **uBlock Origin Lite** e **Fluent New Tab** já instalados. |
| 🧹 **Manutenção** | Limpeza diária de arquivos temporários às 14:00, sem mexer no que acelera o PC. |
| 🛡️ **Segurança mantida** | Windows Update e Defender continuam ligados; drivers vulneráveis bloqueados. A única proteção desligada é a Integridade da Memória, por desempenho (veja os [avisos](#avisos-importantes)). |

👉 **A lista completa, item por item, está em [FUNCIONALIDADES.md](FUNCIONALIDADES.md).**

## 🪟 Escolha a sua versão

| | Windows 11 Pro | Windows 10 Pro 22H2 |
|---|---|---|
| ⬇️ Pacote para o pendrive | [**Windows-Clean-Windows-11-Pro-pendrive.zip**](https://github.com/viniciuscorredeira/windows-clean/releases/latest/download/Windows-Clean-Windows-11-Pro-pendrive.zip) | [**Windows-Clean-Windows-10-Pro-22H2-pendrive.zip**](https://github.com/viniciuscorredeira/windows-clean/releases/latest/download/Windows-Clean-Windows-10-Pro-22H2-pendrive.zip) |
| 📀 XML no repositório | [windows-11/1-pendrive](windows-11/1-pendrive/autounattend-oficial.xml) | [windows-10/1-pendrive](windows-10/1-pendrive/autounattend-oficial.xml) |
| 📘 Guia | [Guia de formatação](windows-11/2-docs/Guia-Formatacao.md) | [Guia de formatação](windows-10/2-docs/Guia-Formatacao.md) |
| 🧾 Especificação | [Especificação funcional](windows-11/2-docs/Especificacao-Funcional.md) | [Especificação funcional](windows-10/2-docs/Especificacao-Funcional.md) |
| 💻 Requisitos | TPM 2.0 e Secure Boot (requisitos normais do 11) | Qualquer PC que rode o 10 |
| ✅ Situação | Revisão 10 (só troca a extensão de anúncios da revisão 9, aprovada em VM) | Revisão 4 (só troca a extensão de anúncios da revisão 3, aprovada em VM) |
| ⚠️ Atenção | — | O Windows 10 **não recebe mais atualizações de segurança** |

**Na dúvida, use o Windows 11.**

## 🚀 Como usar (passo a passo)

> ⏱️ Tempo total: uns 30 a 60 minutos, quase tudo sem você precisar estar na frente do PC.

1. **Baixe a ISO oficial** do Windows **em inglês (Estados Unidos)** no site da Microsoft e grave num pendrive com a Media Creation Tool ou o Rufus. **No Rufus, desmarque todas as personalizações do Windows** (conta local, pular requisitos etc.): elas criam outro arquivo de respostas, que atrapalha o deste projeto.
   > O Windows fica em inglês, mas com formato, teclado e horário do Brasil. O português é um atalho opcional depois.
2. **Baixe o pacote** da **mesma versão** da ISO (tabela acima ou página de [Releases](https://github.com/viniciuscorredeira/windows-clean/releases/latest)) e extraia o `.zip`.
3. **Copie o `autounattend.xml` para a raiz do pendrive**, junto das pastas `boot`, `efi` e `sources`. O arquivo do `.zip` já vem com o nome certo: **não renomeie**. (Se pegar o XML direto do repositório, aí sim renomeie `autounattend-oficial.xml` para `autounattend.xml`: é o único nome que o instalador reconhece.)
4. **Faça backup** do que importa. Exporte os favoritos do navegador (o login de conta no Edge fica bloqueado).
5. **Desconecte o cabo de rede** (e não conecte Wi-Fi) até aparecer a área de trabalho.
6. **Dê boot pelo pendrive.** O instalador vai:
   - parar na tela de discos → escolha o disco (apague as partições antigas se quiser instalação limpa);
   - pedir o **nome do computador** (ex.: `PC-GAMER`; não é o seu nome);
   - pedir o **nome da sua conta** e a senha (pode deixar em branco).
7. **Na área de trabalho, conecte a internet.** O painel **"Configurando seu PC"** abre e instala Visual C++, DirectX e Office. No fim, aperte **R** para reiniciar.
8. **Instale os drivers à mão:** vídeo (site da NVIDIA, AMD ou Intel) e chipset (site da placa-mãe).

Detalhes de cada tela e o que conferir depois: [Guia do Windows 11](windows-11/2-docs/Guia-Formatacao.md) · [Guia do Windows 10](windows-10/2-docs/Guia-Formatacao.md).

## 🎬 O que acontece durante a instalação

```mermaid
flowchart LR
    A[Boot pelo pendrive] --> B[Você escolhe o disco]
    B --> C[Windows copia<br/>os arquivos e reinicia]
    C --> D[Nome do PC]
    D --> D2[Remove os apps<br/>e aplica os ajustes]
    D2 --> E[Você cria a conta]
    E --> F[Primeiro logon:<br/>tema, teclado, Edge,<br/>papel de parede]
    F --> G[Liga a internet]
    G --> H[Painel instala<br/>Visual C++, DirectX, Office]
    H --> I[Reinicia: pronto ✅]
```

<a id="atalhos"></a>
## 🖱️ Atalhos que aparecem na área de trabalho

| Atalho | O que faz | Some sozinho? |
|---|---|---|
| 📊 **Progresso da instalação** | Reabre o painel "Configurando seu PC". | ✅ Quando tudo é instalado (se algo falhar, fica para você tentar de novo) |
| 🇧🇷 **Instalar Português (Brasil)** | Instala o idioma português sem trocar nada; depois você escolhe se troca. | ✅ Depois de instalar |
| 🐧 **Instalar WSL + Ubuntu** | 1º clique liga os recursos e reinicia; 2º clique instala o Linux. | ✅ Depois de instalar |
| 🔑 **Ativar o Windows + Office** | Roda um script de ativação de terceiros, só se você confirmar. Leia os avisos abaixo. | ❌ Fica |

<a id="avisos-importantes"></a>
## ⚠️ Avisos importantes

- **Apaga o disco que você escolher.** Faça backup antes. O XML para na tela de discos justamente para você conferir.
- **Atalho "Ativar o Windows + Office":** ele baixa e executa o script do projeto de terceiros [Microsoft Activation Scripts](https://github.com/massgravel/Microsoft-Activation-Scripts) (`get.activated.win`). **Não é da Microsoft**, ativar sem licença válida pode violar os termos de uso do Windows e do Office, e a responsabilidade é de quem usa. Nada roda sem você clicar e confirmar com **S**. Se você tem licença própria, ignore ou apague o atalho.
- **Papel de parede:** a imagem padrão (Kame House, de Dragon Ball) é de terceiros e os direitos são dos seus autores. Para trocar, substitua o [`4-gerador/assets/PapelDeParede.jpg`](windows-11/4-gerador/assets/PapelDeParede.jpg) da versão e siga a seção "Trocar o papel de parede" do `CLAUDE.md` dela (no Windows 11, o XML oficial precisa de um passo a mais).
- **Integridade da Memória (VBS/HVCI) fica desligada** para ganhar desempenho em jogos. É uma troca consciente: menos uma camada de proteção contra ataques ao kernel.
- **Bloqueador de anúncios:** vem o **uBlock Origin Lite**. O uBlock Origin clássico usa um formato antigo de extensão (Manifest V2) que o Edge doméstico deixou de instalar em novembro de 2026.
- **Windows 10:** sem atualizações de segurança desde o fim do suporte. Use o 11 sempre que o PC permitir.

## ❓ Perguntas frequentes

<details>
<summary><b>Preciso de internet durante a instalação?</b></summary>

Não. Na verdade, é melhor ficar **sem** internet até a área de trabalho aparecer. Depois, conecte: o painel faz o resto.
</details>

<details>
<summary><b>Por que o Windows fica em inglês?</b></summary>

O XML foi montado e testado para a ISO em inglês (Estados Unidos); com ISO de outro idioma, partes da instalação podem falhar. Formato de data, moeda, teclado e fuso já ficam brasileiros. Se quiser o Windows em português, use o atalho **Instalar Português (Brasil)**.
</details>

<details>
<summary><b>Funciona em notebook?</b></summary>

Funciona, mas o XML é pensado para desktop: o plano de energia máximo e o "nunca suspender" gastam mais bateria. Ajuste o plano de energia depois, se for o caso.
</details>

<details>
<summary><b>Por que o Edge diz "gerenciado pela sua organização"?</b></summary>

É assim que o Edge avisa que existem políticas configuradas, no caso as otimizações deste projeto. Ninguém está controlando o seu navegador. A lista completa aparece em `edge://policy`.
</details>

<details>
<summary><b>Por que não consigo entrar com a minha conta Microsoft no Edge?</b></summary>

Contas Microsoft pessoais fazem o Edge ignorar boa parte das otimizações. Para garantir que elas sempre valham, o login fica bloqueado. Leve seus favoritos por **Exportar/Importar favoritos**.
</details>

<details>
<summary><b>Como confiro se tudo foi aplicado?</b></summary>

Rode o verificador da sua versão como Administrador:

```powershell
powershell -ExecutionPolicy Bypass -File .\Verificar.ps1
```

Ele mostra OK ou FALHOU para cada item (88 no Windows 11, 87 no Windows 10).
</details>

<details>
<summary><b>Posso usar num PC de empresa ou com domínio?</b></summary>

Não é o objetivo. O projeto é para PC pessoal, com conta local.
</details>

<a id="estrutura"></a>
## 🗂️ Estrutura do repositório

```
windows-clean/
├── README.md              ← você está aqui
├── FUNCIONALIDADES.md     ← tudo o que o XML faz, item por item
├── LICENSE
├── bancada/               ← cópias locais para testar em VM (fora do GitHub)
├── windows-11/            ← versão Windows 11 Pro
│   ├── 1-pendrive/        ← ⭐ o XML pronto para usar
│   ├── 2-docs/            ← guia, especificação, roteiro de teste
│   ├── 3-fontes/          ← scripts que vão dentro do XML
│   ├── 4-gerador/         ← build.ps1 que monta o XML
│   └── 5-testes/          ← verificador e criação de VM de teste
└── windows-10/            ← versão Windows 10 Pro 22H2 (mesma organização)
```

<a id="modificar"></a>
## 🛠️ Para quem quer modificar

O XML é montado pelo `build.ps1`, e não editado à mão (a exceção é o atalho de ativação do Windows 11, veja a nota no fim desta seção):

1. A base vem do gerador público [schneegans.de/windows/unattend-generator](https://schneegans.de/windows/unattend-generator/); as opções ficam no `build.ps1`.
2. Os ajustes próprios ficam em `3-fontes/` (`Sistema-Extra.cmd`, `PosInternet.ps1` etc.) e alguns direto no `build.ps1` (variáveis `$sistema` e `$defaultUser`); o build embute tudo no XML.
3. Rode o build numa pasta temporária, compare com o XML atual e só então substitua:
   ```powershell
   cd windows-11\4-gerador
   .\build.ps1 -Out $env:TEMP\novo.xml
   ```
4. Teste numa VM do Hyper-V com `5-testes/CriarVM-Teste.ps1`, seguindo o roteiro em `2-docs/Roteiro-Teste-Final.md`.

O `CLAUDE.md` de cada versão explica o fluxo completo, as armadilhas conhecidas (limite de tamanho do gerador, codificação dos arquivos) e as decisões já tomadas.

> **Windows 11:** o XML oficial tem o atalho de ativação acrescentado depois do build. Siga o passo 4 do [CLAUDE.md](windows-11/CLAUDE.md) para levar mudanças a ele. **Windows 10:** a saída do build já é o XML oficial.

## 🙏 Créditos e licença

- Base do XML: [Unattend Generator](https://schneegans.de/windows/unattend-generator/), de Christoph Schneegans.
- Extensões instaladas no Edge: [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) e [Fluent New Tab](https://microsoftedge.microsoft.com/addons/detail/fluent-new-tab/hcohjkajcimobdddlnfnfhdfnbapondc), de seus respectivos autores.
- Código e documentação deste repositório: [licença MIT](LICENSE). Marcas e softwares de terceiros pertencem aos seus donos.
