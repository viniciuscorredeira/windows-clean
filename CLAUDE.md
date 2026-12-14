# CLAUDE.md: mapa do repositório para agentes de IA

Repositório **Windows Clean** (público: https://github.com/viniciuscorredeira/windows-clean, licença MIT): `autounattend.xml` que instala e configura o Windows sem intervenção. O usuário fala **português do Brasil** e prefere explicações simples e diretas.

## Onde está cada coisa

| Preciso de... | Vá em |
|---|---|
| Regras, fluxos e armadilhas do Windows 11 (revisão 10) | `windows-11/CLAUDE.md` (leia antes de mexer) |
| Regras, fluxos e armadilhas do Windows 10 Pro 22H2 (revisão 4) | `windows-10/CLAUDE.md` (leia antes de mexer) |
| O XML que vai para o pendrive | `windows-1x/1-pendrive/autounattend-oficial.xml` |
| Fonte da verdade de cada funcionalidade (F-xxx, hashes, histórico, pendências) | `windows-1x/2-docs/Especificacao-Funcional.md` |
| Scripts embutidos no XML | `windows-1x/3-fontes/` |
| Montar o XML de novo | `windows-1x/4-gerador/build.ps1` |
| Verificador e criação de VM | `windows-1x/5-testes/` |
| Vitrine do GitHub | `README.md` e `FUNCIONALIDADES.md` (raiz) |
| Bancada de teste em VM (XML copiado, ISO do verificador) | `bancada/windows-11` e `bancada/windows-10` (**fora do Git**) |
| Versões antigas | `windows-1x/9-legado/` (**fora do Git**) |

## Regras gerais

- Não registrar dados do PC do usuário (modelo de CPU, GPU, placas, nome da conta ou do computador) em arquivos, commits ou memória.
- `.gitattributes` desliga a conversão de quebras de linha: os tamanhos e SHA-256 dos XMLs estão documentados e precisam bater.
- Ao incluir, mudar ou remover uma funcionalidade F-xxx: atualizar a especificação da versão **e** a `FUNCIONALIDADES.md` da raiz.
- Commit e push só quando o usuário pedir. Os pacotes da Release (`Windows-Clean-Windows-1x-...-pendrive.zip`, com `autounattend.xml` + `LEIA-ME.txt`) só mudam quando um XML muda.
- Nunca rodar no PC do usuário scripts que mudam o sistema sem pedir; testes reais são em VM Hyper-V.
