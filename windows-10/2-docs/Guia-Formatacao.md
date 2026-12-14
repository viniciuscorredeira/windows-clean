# Guia de formatação: Windows 10 Pro 22H2 (autounattend-oficial.xml)

Windows 10 Pro 22H2, focado em programação e jogos. Revisão 3, aprovada em VM em 10/12/2026.

É a versão para Windows 10 da pasta `windows-11` (Windows Clean). As configurações são as mesmas do XML do Windows 11 (revisão 7); este guia explica **o que muda** e o passo a passo. Para o detalhe de cada otimização (latência, debloat, políticas), o guia do Windows 11 continua valendo, com as exceções da seção 2.

---

## 1. Antes de tudo: suporte

**O Windows 10 não recebe mais atualizações de segurança.** O suporte normal acabou em 14/10/2025, e a extensão paga para uso doméstico (ESU) acabou em 13/10/2026. O Windows Update ainda entrega definições do antivírus (Defender), mas não corrige mais falhas do sistema.

Na prática:
- Prefira o **Windows 11** sempre que o PC aceitar.
- Use o Windows 10 em PC que não roda o 11 ou quando algum programa ou jogo exigir o 10.
- Mantenha navegador, jogos e programas atualizados: eles continuam recebendo correções mesmo no Windows 10.

## 2. O que muda em relação ao Windows 11

**Saiu (só existe no Windows 11):**
- barra de tarefas à esquerda e "Finalizar tarefa" no clique direito da barra;
- menu de contexto clássico (no Windows 10 ele já é o clássico);
- Widgets, Recall, IA do Paint e do Bloco de Notas, seção "Recomendado" do Iniciar e Galeria do Explorador;
- `sudo` do Windows;
- botões Explorador e Configurações ao lado do Ligar no Iniciar;
- **DNS criptografado (DoH):** o Windows 10 não tem esse recurso no sistema. Fica o DNS comum do Google. Se quiser criptografia, ligue no navegador (Edge: Configurações → Privacidade → "Usar DNS seguro").
- **Proteção do LSA:** a forma usada no 11 não existe no 10; a do 10 grava uma trava no firmware difícil de desfazer, então ficou de fora.

**Entrou (só no Windows 10):**
- Menu Iniciar **sem blocos** (tiles) e sem a lista "Mais usados";
- barra sem "Notícias e interesses" (o clima), sem "Reunir agora", sem o botão da Cortana e sem o de Pessoas;
- **Windows Update preso no Windows 10 22H2:** ele não oferece a troca para o Windows 11 sozinho;
- o atalho **"Ativar o Windows + Office"** já vem do gerador (no 11 ele foi colado à mão no XML), e as mensagens dele ficaram sem acentos para não aparecerem com letras trocadas.

**Igual ao Windows 11:** tema escuro, Desempenho Máximo, USB/PCIe/placa de rede sem economia de energia, HAGS, Modo de Jogo, jogos em janela otimizados, Integridade da Memória desligada, políticas de privacidade, apps removidos (Loja, Xbox, OneDrive, Teams...), ssh-agent automático, limpeza diária de temporários às 14:00, painel de progresso, Visual C++/DirectX/Office automáticos, atalhos opcionais de Português (Brasil) e WSL + Ubuntu, papel de parede.

**Edge otimizado (revisões 3 e 4):** o Edge já vem pronto para ser o navegador do dia a dia, sem precisar instalar outro:
- sem Copilot, barra lateral e IA; sem compras, jogos, propagandas e notícias na nova guia;
- **Google** como buscador da barra de endereço, com sugestões enquanto você digita;
- leve: não fica aberto escondido, não abre com o Windows, abas paradas há 5 minutos dormem;
- privacidade: diagnóstico desligado, "Não rastrear" e prevenção de rastreamento Equilibrada;
- extensões **uBlock Origin Lite** (bloqueia anúncios e rastreadores) e **Fluent New Tab** (nova guia limpa) instaladas sozinhas. Dá para desligar, não desinstalar;
- **login de conta bloqueado:** não dá para entrar com conta Microsoft no Edge, então não há sincronização. Antes de formatar, exporte os favoritos (Ctrl+Shift+O → "..." → Exportar favoritos) e depois importe.

O Edge mostra "Seu navegador é gerenciado pela sua organização": é normal, é como o Windows indica as políticas. As opções travadas aparecem em cinza nas configurações; a lista completa está em `edge://policy`.

**Por que o uBlock Origin Lite:** o uBlock Origin clássico usa um formato antigo de extensão (Manifest V2) que o Edge doméstico deixou de instalar em novembro de 2026. O Lite é do mesmo autor, no formato novo, e bloqueia anúncios e rastreadores do mesmo jeito para o uso comum.
## 3. Riscos que sobram

Os mesmos do Windows 11 (Integridade da Memória desligada, Xbox removido, economia de energia desligada), mais:
- **Sem correções de segurança** (seção 1).
- **Windows Update preso no 22H2:** se um dia você quiser o Windows 11 por atualização, apague as três chaves em `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` (`TargetReleaseVersion`, `ProductVersion`, `TargetReleaseVersionInfo`). O melhor, porém, é formatar com o XML do Windows 11.
- **Anti-cheat e jogos novos:** alguns jogos recentes deixaram de suportar o Windows 10.
- **WSL2:** funciona no Windows 10 22H2, mas recursos mais novos do WSL podem chegar só no 11.

## 4. Passo a passo da formatação real

**Antes de começar**

1. **Faça backup** de tudo que importa no disco do Windows (C:).
2. **Crie o pendrive** com a **Media Creation Tool do Windows 10** (página "Download Windows 10" da Microsoft):
   - Idioma: **English (United States)**; edição: Windows 10; arquitetura: 64 bits.
   - **Não use as opções de personalização do Rufus**: elas injetam outro arquivo de respostas.
3. **Copie o XML para a raiz do pendrive:** copie `1-pendrive\autounattend-oficial.xml` e **renomeie para `autounattend.xml`**. Deve haver só um XML na raiz.
4. **Na BIOS:** virtualização da CPU ligada (SVM na AMD, VT-x na Intel). TPM e Secure Boot não são exigidos pelo Windows 10, mas deixe ligados se existirem (alguns anti-cheats pedem).
5. **Tire o cabo de rede.**

**Durante a instalação**

6. Dê boot pelo pendrive.
7. **Tela de discos:** selecione **somente o disco do Windows**, apague as partições **dele** e clique em Next. Não mexa nos outros discos.
8. **Nome do computador:** até 15 caracteres (letras, números e hífen), diferente do nome da sua conta.
9. Se aparecer a tela de rede, clique em **"I don't have internet"** e depois em **"Continue with limited setup"**.
10. **Nome da conta:** digite o nome que quiser (já é administradora). Na senha, **deixe em branco e clique em Next**.
11. O Windows entra sozinho. Espere a área de trabalho estabilizar (1–2 min).

**Depois da instalação**

12. **Ligue o cabo de rede.** O painel "Configurando seu PC" abre sozinho e mostra o progresso do Visual C++, DirectX e Office (15 a 40 min). Fechar o painel não interrompe nada; o atalho "Progresso da instalação" reabre. No fim, ele oferece **[R] Reiniciar agora**.
13. **Atalhos opcionais na área de trabalho:**
    - **"Instalar Português (Brasil)":** instala o pacote de idioma sem trocar o idioma do Windows (testado no Windows 10).
    - **"Instalar WSL + Ubuntu":** clique, reinicie, clique de novo.
    - **"Ativar o Windows + Office":** pede confirmação (S/N) antes de baixar qualquer coisa.
14. Entre com a sua conta no Office.
15. **Ajustes manuais de latência** (iguais ao Windows 11): driver de vídeo completo do site do fabricante (instalação personalizada), cada monitor na taxa máxima, FreeSync/G-SYNC, modo de baixa latência no driver, limite de FPS uns 3 abaixo do Hz e overlays desligados.

**Logs, se algo der errado**

- `C:\ProgramData\PosFormatacao\PosInternet.log`: Office, VC++, DNS e placa de rede.
- `C:\ProgramData\LimpezaTemp\Limpeza.log`: limpeza diária.
- `C:\Windows\Setup\Scripts\*.log`: etapas da instalação.

**Plano de resgate:** se a instalação travar, aperte **Shift+F10**, renomeie o XML do pendrive (ex.: `ren D:\autounattend.xml desligado.xml`) e reinicie; a instalação volta a ser manual.

## 5. Teste em máquina virtual

Veja o [Roteiro-Teste-Final.md](Roteiro-Teste-Final.md).
