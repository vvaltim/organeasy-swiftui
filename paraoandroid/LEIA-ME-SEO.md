# OrganEasy: Controle Financeiro no Android: prints e SEO

## O que tem nesta pasta

| Item | Uso na Play Console |
|---|---|
| `<idioma>/celular/` | Prints de celular, 1080 × 1920 |
| `<idioma>/tablet/` | Prints de tablet (7 e 10 polegadas), 1200 × 1600 |
| `imagem-destaque-1024x500.png` | Imagem de destaque (obrigatória na Play), uma só para todos os idiomas |
| `textos/<idioma>.txt` | Título, descrição curta e descrição completa prontos para colar |
| `icone-512.png` | Ícone da ficha |

As pastas já usam os códigos de idioma da Play Console. Fichas (6): en-US, es-ES, fr-FR, it-IT, pt-BR, pt-PT.
Sem prints próprios: pt-PT. Nesses, a Play mostra os do idioma padrão (pt-BR).


Os prints vieram dos que estão na App Store em 23/12/2026, sem esticar nem cortar: só o fundo foi estendido até a proporção da Play. As telas são da versão iOS; confira num aparelho Android se o visual bate antes de publicar. Para refazer: pasta `play-loja/` do repositório `zupiti/auto`.

## Como a busca do Android funciona

**Na Play não existe campo de palavras-chave.** O Google lê o texto da ficha, como numa página da web.

| | App Store | Google Play |
|---|---|---|
| Nome | 30 caracteres | Título, 30 caracteres. É o que mais pesa |
| Segunda linha | Subtítulo, 30 | Descrição curta, 80. Conta para a busca |
| Palavras-chave | Campo escondido, 100 | Não existe |
| Descrição | Não conta para a busca | Conta. Até 4.000 caracteres |

Por isso as palavras que no iPhone ficam escondidas foram para frases de verdade: na descrição curta e num trecho novo no fim da descrição completa.

## Nossa estratégia

Disputar primeiro contas a pagar e controle de gastos sem conectar o banco, que é um diferencial claro. A aba de investimentos entra como apoio, sem soar como recomendação.

1. **Título igual ao do iPhone:** "OrganEasy: Controle Financeiro".
2. **Descrição curta com o que falta no título:** "Organize boletos, gastos e receitas do mês, sem planilha e sem banco"
3. **Descrição completa sem repetição forçada.** Repetir palavra em lista derruba a posição e pode reprovar a ficha.
4. **Uma ficha por idioma,** com texto próprio. Fora do inglês a disputa é menor.
5. **Categoria:** Apps › Finanças. Tags mais próximas de: Controle financeiro, Orçamento, Investimentos (escolher entre as que a Play Console oferecer).

### Palavras que queremos disputar

| Grupo | Português | Inglês |
|---|---|---|
| Principal | controle financeiro, controle de gastos | budget planner, expense tracker |
| Diferencial | sem conectar o banco | no bank login budget |
| Hábito | contas a pagar, vencimento de boletos | bill reminder, monthly bills |
| Situação | salário vai cobrir as contas | paycheck planning |

São escolhas pelo conteúdo do app e pelas palavras-chave que já usávamos no iPhone, não por volume de busca medido. Os textos novos não foram revisados por falantes nativos.

## O que pesa além do texto

- **Quem vê e instala:** os dois primeiros prints e o ícone decidem.
- **Quem instala e continua:** desinstalação rápida faz o app cair.
- **Notas e respostas:** responder às avaliações e pedir nota só depois de um bom momento no app.
- **Estabilidade:** a Play reduz a exposição de apps com mais de 1,09% dos usuários diários com fechamento inesperado ou 0,47% com travamento. Acompanhar no Sentry.
- **Google comum:** a página da Play também aparece na busca da web. Quando o app estiver no ar, pôr o link dela no site e em olapp.com.br.

## O que não escrever

No título, no ícone e na descrição curta a Play não aceita: "grátis", "o melhor", "nº 1", preço, promoção, emoji ou "baixe agora". Também não citar iPhone, App Store ou concorrentes.

## Primeiras quatro semanas

1. **Publicar** com todas as fichas e anotar visitas e instalações por idioma.
2. **Semana 2:** ver na Play Console, em aquisição de usuários, quais buscas trazem gente.
3. **Semana 3:** testar um elemento por vez nos experimentos da ficha: primeiro print, depois descrição curta.
4. **Semana 4:** manter o que ganhou e reforçar no texto as buscas que já funcionam.
