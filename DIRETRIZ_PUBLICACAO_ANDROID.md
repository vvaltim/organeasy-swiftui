# Publicar OrganEasy: Controle Financeiro no Android

## Onde estão os prints e os textos

Tudo da ficha da Google Play está no GitHub, na pasta **`paraoandroid/`** da branch **`develop/nathan`** de https://github.com/vvaltim/organeasy-swiftui.git

Os prints, o banner e o ícone **não ficam neste computador** (foram apagados daqui para poupar espaço, de propósito e sem apagar no GitHub). O `git status` não mostra nada de errado: é assim mesmo. Os textos e o guia de SEO (`paraoandroid/LEIA-ME-SEO.md`) continuam aqui.

### Trazer os prints de volta

Num computador novo, `git clone` já traz tudo. Neste, dentro da pasta do repositório:

```bash
git ls-files -z -- "paraoandroid" | git update-index -z --no-skip-worktree --stdin
```

```bash
git checkout -- "paraoandroid"
```

### Apagar daqui depois de publicar (sem apagar no GitHub)

```bash
python3 /Users/nathan.oliveira/Documents/games/auto/play-loja/tira_local.py "/Users/nathan.oliveira/Documents/games/auto/organeasy-swiftui"
```

## O que usar na Play Console

| Campo | Arquivo |
|---|---|
| Título, descrição curta e completa | `paraoandroid/textos/<idioma>.txt` (6 idiomas) |
| Ícone 512 × 512 | `paraoandroid/icone-512.png` |
| Imagem de destaque 1024 × 500 | `paraoandroid/imagem-destaque-1024x500.png` |
| Prints de celular | `paraoandroid/<idioma>/celular/` |
| Prints de tablet | `paraoandroid/<idioma>/tablet/` |
| Categoria | Apps › Finanças |
| Nome do pacote | ainda não há projeto Android; quando criar, usar `com.zptstudio.<nome>` |

## Antes de enviar

- Idioma padrão da ficha: `pt-BR`.
- Conferir num aparelho Android se as telas batem com os prints, e se todo recurso citado no texto existe na versão Android (compras, avisos, widgets).
- Sentry e Firebase Analytics ligados na build da loja; anúncio de teste no debug e real só na release.
- Build em `.aab`, assinada com a chave de envio do app. A chave nunca vai para o git.
