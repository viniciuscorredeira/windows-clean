# Windows 10 Pro 22H2 sem intervenção (programação + jogos)

Versão para Windows 10 da pasta `windows-11` (Windows Clean). Mesmas configurações, adaptadas ao Windows 10.

- 📀 **XML para o pendrive:** `1-pendrive\autounattend-oficial.xml` (copie para a raiz do pendrive como `autounattend.xml`).
- ⚠️ **Atenção:** o Windows 10 não recebe mais atualizações de segurança da Microsoft. Use sabendo disso.
- ✅ **Situação:** projeto **finalizado** em 10/12/2026 (revisão 3 aprovada em VM). ⏳ Revisão 4 (14/12/2026): uBlock Origin Lite no lugar do uBlock Origin, que deixou de instalar; teste em VM pendente. Histórico: revisão 1 aprovada em VM em 10/12/2026 (81 de 82 verificações OK; só a esperada "Tarefa PosFormatacao registrada" falhou). O atalho "Instalar Português (Brasil)" também funcionou. ✅ Revisão 2 (janela do nome do PC em português, aviso do Office no atalho Ativar, sugestões do Edge, painel que não congela) aprovada em VM no mesmo dia. ✅ Revisão 3 (Edge otimizado: sem IA, Google, leve, sem login de conta, uBlock Origin e Fluent New Tab) aprovada em VM no mesmo dia.

## O que muda em relação ao Windows 11

- Sem as opções que só existem no 11 (barra à esquerda, Widgets, menu de contexto clássico, Sudo, Recall/IA).
- Menu Iniciar sem blocos, sem "Mais usados"; barra sem "Notícias e interesses", Cortana, Pessoas e "Reunir agora".
- O Windows Update fica preso no Windows 10 22H2 (não oferece o Windows 11).
- DNS do Google sem criptografia no sistema (o Windows 10 não tem esse recurso; o navegador pode ter).

## 📌 Pendências

- ✅ Verificador (`5-testes\Verificar.ps1`) adaptado para o Windows 10: 87 verificações.
- ✅ Testado numa VM com a ISO oficial do Windows 10 em inglês (bancada em `bancada\windows-10`).
- ✅ Atalho "Instalar Português (Brasil)" testado no Windows 10.
- ✅ Documentação em `2-docs\`: [guia de formatação](2-docs/Guia-Formatacao.md), [roteiro de teste](2-docs/Roteiro-Teste-Final.md) e [especificação](2-docs/Especificacao-Funcional.md).
- 💤 Proteção do LSA fora até você decidir (no Windows 10 ela grava uma trava no firmware, difícil de desfazer).
