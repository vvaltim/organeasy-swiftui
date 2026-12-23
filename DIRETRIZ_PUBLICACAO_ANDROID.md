# Publicar OrganEasy: Controle Financeiro no Android

## Onde estão os prints e os textos

Tudo da ficha da Google Play está no Google Drive do dono, na pasta **[OrganEasy](https://drive.google.com/drive/folders/1infqtSkEVPVAG-sdulLCkaxmasO1K2Gm)**, dentro de [Apps na Google Play](https://drive.google.com/drive/folders/12UY-9lHulKg-XgTDqJBhRDrKGU4Ltm3y): prints por idioma, imagem de destaque, ícone, textos, guia de SEO (`LEIA-ME-SEO.md`) e `ACESSO-E-LOGIN.md`.

Nada disso fica neste computador nem no git, de propósito. **Para publicar:** entre no Drive com essa conta, clique com o botão direito na pasta do app e escolha **Fazer download** (vem um .zip). Depois de publicar, apague a cópia baixada; o Drive continua com tudo.

A pasta é privada. Não ponha prints, textos nem senhas no git.

## O que usar na Play Console

| Campo | Arquivo na pasta do Drive |
|---|---|
| Título, descrição curta e completa | `textos/<idioma>.txt` (6 idiomas) |
| Ícone 512 × 512 | `icone-512.png` |
| Imagem de destaque 1024 × 500 | `imagem-destaque-1024x500.png` |
| Prints de celular | `<idioma>/celular/` |
| Prints de tablet | `<idioma>/tablet/` |
| Categoria | Apps › Finanças |
| Nome do pacote | ainda não há projeto Android; quando criar, usar `com.zptstudio.<nome>` |

## Login e restrições de acesso

Para preencher **Play Console › Conteúdo do app › Acesso de apps**.

| Item | Resposta |
|---|---|
| Login | Não tem login. O app abre e funciona sem conta. |
| O que marcar | Todas ou algumas funcionalidades têm acesso restrito (e colar os passos abaixo) |

### Outras restrições

- Versão grátis mostra os 3 primeiros itens do ranking; o restante exige Premium.
- Ranking usa dados públicos de mercado (precisa de internet).

### Usuário de teste

Não precisa: o app não tem conta.

### Como testar

1. Cadastre uma conta ou lançamento.
2. Abra a aba Investments: Get started, escolha perfil e setor, "See my ranking".
3. No ranking, toque em Filters para ver os planos Premium.

### Falta confirmar

Não há pasta de código Android no projeto; confirmar o que valerá nessa versão.

Informações tiradas das notas de revisão da App Store e do código em 23/12/2026. Confira na versão Android.

## Antes de enviar

- Idioma padrão da ficha: `pt-BR`.
- Conferir num aparelho Android se as telas batem com os prints, e se todo recurso citado no texto existe na versão Android (compras, avisos, widgets).
- Sentry e Firebase Analytics ligados na build da loja; anúncio de teste no debug e real só na release.
- Build em `.aab`, assinada com a chave de envio do app. A chave nunca vai para o git.
