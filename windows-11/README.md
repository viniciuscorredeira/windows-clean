# 🪟 Windows Clean: Windows 11

Instalação automática do **Windows 11 Pro** para um PC de **programação + jogos** 🎮👨‍💻: baixa latência, pouca coisa em segundo plano e privacidade. Feito a partir do gerador [schneegans.de](https://schneegans.de/windows/unattend-generator/) com ajustes próprios.

## 🚀 Vou formatar o PC: o que eu uso?

1. Baixe a **ISO oficial do Windows 11 em inglês (EUA)** e grave no pendrive.
2. Copie o **único** XML de [1-pendrive](1-pendrive), ⭐ `autounattend-oficial.xml`, para a **raiz do pendrive** e renomeie para **`autounattend.xml`** (o instalador do Windows só lê esse nome).
   - ✅ Revisão 7 (com a limpeza diária de temporários às 14:00) aprovada em VM em 10/12/2026; ✅ revisão 8 (janela do nome do PC em português, aviso do Office no atalho Ativar, sugestões do Edge) aprovada em VM no mesmo dia; ✅ revisão 9 (Edge otimizado: sem IA, Google, leve, sem login de conta, uBlock Origin e Fluent New Tab) aprovada em VM no mesmo dia; só o atalho "Ativar o Windows + Office" não foi testado.

3. **Cabo de rede desconectado** até aparecer a área de trabalho.
4. Siga o passo a passo do [Guia de formatação](2-docs/Guia-Formatacao.md) (drivers de vídeo e monitor são manuais).
5. Opcional: rode [5-testes/Verificar.ps1](5-testes/Verificar.ps1) como Administrador para conferir tudo (88 verificações).

## 🗂️ Mapa da pasta

| Pasta | O que tem | Mexo nela? |
|---|---|---|
| 📀 [1-pendrive](1-pendrive) | O XML oficial pronto (saída final) | Só copiar. **Não editar à mão.** |
| 📚 [2-docs](2-docs) | Especificação, lista de funcionalidades, guia e roteiro de teste | Ler |
| 🧾 [3-fontes](3-fontes) | Scripts que vão **dentro** do XML (pós-internet, painel, energia) | Para mudar o comportamento |
| 🏭 [4-gerador](4-gerador) | `build.ps1` monta os XMLs; imagem do papel de parede | Para gerar de novo |
| 🧪 [5-testes](5-testes) | Verificador, criação da VM de teste, testes simulados | Para testar |
| 🗄️ `9-legado` | Versões antigas guardadas (só no PC, fora do GitHub) | Não usar |

## 📚 Documentos

| Documento | Para quê |
|---|---|
| [Especificacao-Funcional.md](2-docs/Especificacao-Funcional.md) | Todas as funcionalidades (F-xxx), validação, riscos, hashes, histórico |
| [Funcionalidades-oficial.md](2-docs/Funcionalidades-oficial.md) | Tabela visual de tudo o que o XML faz, com emojis |
| [Guia-Formatacao.md](2-docs/Guia-Formatacao.md) | Passo a passo da formatação real e do teste em VM |
| [Roteiro-Teste-Final.md](2-docs/Roteiro-Teste-Final.md) | Checklist do teste em VM, fase por fase |

## 🖱️ Atalhos que o XML cria na área de trabalho

| Atalho | O que faz | Some sozinho? |
|---|---|---|
| 📊 Progresso da instalação | Reabre o painel "Configurando seu PC" | ✅ Quando a rotina pós-internet termina |
| 🇧🇷 Instalar Português (Brasil) | Instala o pacote de idioma pt-BR | ✅ Depois de instalar |
| 🐧 Instalar WSL + Ubuntu | 1º clique liga os recursos; 2º instala o WSL2 + Ubuntu | ✅ Depois de instalar |
| 🔑 Ativar o Windows + Office | Roda o script de get.activated.win, com confirmação | ❌ Fica |

## 📌 Pendências

✅ Projeto **finalizado** em 10/12/2026 (revisão 9, Edge otimizado, aprovada em VM). ⏳ Revisão 10 (14/12/2026): uBlock Origin Lite no lugar do uBlock Origin, que deixou de instalar; teste em VM pendente.

- 💤 **L-05:** variante sem requisitos fora de uso (teste suspenso).
- 🧰 A bancada de teste `..\bancada\windows-11` está em dia com o oficial e a `verificar10.iso` (ver [Roteiro](2-docs/Roteiro-Teste-Final.md)).
