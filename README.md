# Produção agrícola dos EUA com SQL

Análise em SQL (SQLite) de dados de produção de leite, queijo, iogurte, mel e café nos estados dos EUA. Os dados são do USDA, o Departamento de Agricultura dos EUA.

O cenário é o de uma analista que responde, com consultas SQL, as perguntas que um gerente traz para relatórios, reuniões e decisões. Para isso, o projeto:

- mede a produção de cada produto em cada estado;
- aponta tendências e anomalias nos dados;
- sugere, com base nos números, onde vale prestar mais atenção.

Este é o projeto final do curso *SQL for Data Science* (UC Davis, Coursera).

## O que tem aqui

```
data/                              CSV originais (USDA NASS)
sql/01_criar_tabelas.sql           estrutura das tabelas
sql/02_perguntas_do_negocio.sql    9 perguntas de negócio, com resposta
sql/03_tendencias_e_anomalias.sql  tendências e checagens de qualidade
scripts/montar_banco.py            monta o banco e roda tudo
```

## Como rodar

Você só precisa do Python 3, sem instalar nada a mais:

```bash
python scripts/montar_banco.py
```

O script cria o arquivo `producao.db`, carrega os CSV e mostra o resultado de todas as consultas. Também dá para abrir o `producao.db` em qualquer editor SQL, como o DBeaver ou o DB Browser for SQLite.

## Perguntas de negócio

| # | Pergunta | Resposta | Técnica |
|---|---|---|---|
| 1 | Produção total de leite em 2023 | 91.812.000.000 lb | `SUM` + `WHERE` |
| 2 | Estados com mais de 100 milhões de lb de queijo em abril de 2023 | 2 (Wisconsin e Califórnia) | `JOIN` + filtros |
| 3 | Produção de café em 2011 | 7.600.000 lb | `SUM` |
| 4 | Produção média de mel por estado em 2022 | 3.133.275 lb | `AVG` |
| 5 | Código ANSI de cada estado | ex.: Flórida = 12 | consulta simples |
| 6 | Queijo de abril de 2023 em todos os estados, inclusive sem produção | ex.: New Jersey = 4.889.000; Delaware = sem produção | `LEFT JOIN` |
| 7 | Iogurte de 2022 nos estados que também têm queijo em 2023 | 1.171.095.000 lb | subconsulta com `IN` |
| 8 | Estados sem registro de leite em 2023 | 26 | `NOT IN` + cuidado com `NULL` |
| 9 | Média do café nos anos em que o mel passou de 1 milhão de lb | 6.426.666,67 lb | subconsulta para não contar o mesmo ano duas vezes |

## Tendências e anomalias

**Leite.** Califórnia e Wisconsin lideram, seguidos de Texas, Idaho e Nova York. Os dados de 2023 vão só de janeiro a maio. Por isso, comparar o total de 2023 com anos completos daria a falsa impressão de uma queda enorme.

**Queijo.** A produção anual cresceu todos os anos, de 12,6 bilhões de lb (2017) para 14,1 bilhões (2022). Wisconsin é o maior produtor, com folga.

**Mel.** A produção total caiu cerca de 20% em três anos: de 156,9 milhões de lb (2019) para 125,3 milhões (2022). O pico da série foi em 1987. Dakota do Norte sozinha produz quase três vezes mais que a Califórnia, a segunda colocada. Isso deixa o país muito dependente de um único estado.

**Café.** Só o Havaí produz café no país. A produção teve o pico nos anos 1950, despencou nos anos 1970 e 1980 e se recuperou a partir dos anos 1990. Os dados vão até 2016.

**Iogurte.** O número de estados com dados caiu de 4 (2015 a 2018) para só 2 em 2022, Califórnia e Nova York. A produção não ficou necessariamente concentrada nesses dois: é provável que os outros estados tenham deixado de ser reportados.

## Qualidade dos dados

- **Números com vírgula.** Os CSV trazem valores como `"1,035,000"`. Se forem importados direto, viram texto, e aí `SUM`, `AVG` e as comparações dão resultado errado. O script tira as vírgulas antes de gravar.
- **Mensal e anual na mesma tabela.** Leite e queijo têm linhas mensais (`JAN` a `DEC`) e uma linha anual (`YEAR`) para o mesmo ano. Um `SUM` sem filtrar `Period` conta a produção duas vezes. Em 2022, a soma ingênua do leite dá 443 bilhões de lb, quando o total anual é 226 bilhões.
- **Linhas sem estado.** 453 linhas de queijo e 4 de leite não têm `State_ANSI`. São totais agregados ("outros estados"). Sem um `JOIN` com `state_lookup`, essas linhas aparecem como se fossem mais um estado.
- **Valores `(D)`.** O USDA oculta o número quando ele revelaria os dados de uma empresa só. Esses valores ficam como texto e não devem ser tratados como zero.

## Sugestões para o negócio

1. **Mel:** acompanhar de perto a queda de produção e a dependência da Dakota do Norte. Vale investigar as causas, como clima ou perda de colmeias, nos principais estados.
2. **Queijo:** concentrar o marketing em Wisconsin e na Califórnia, que juntos responderam por cerca de 43% da produção de abril de 2023.
3. **Iogurte:** antes de tomar decisões, confirmar com o USDA se os estados que pararam de aparecer pararam de produzir ou só deixaram de ser reportados.
4. **Relatórios de leite:** sempre comparar períodos equivalentes (por exemplo, janeiro a maio contra janeiro a maio) enquanto o ano não estiver fechado.

## Fonte dos dados

USDA National Agricultural Statistics Service (NASS), dados públicos, conforme distribuídos no projeto final do curso.
