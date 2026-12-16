-- Tendências, anomalias e checagens de qualidade dos dados


-- A. Os 5 maiores produtores de leite em 2023 (jan a mai)
SELECT s.State, SUM(m.Value) AS leite_2023
FROM milk_production m
JOIN state_lookup s ON s.State_ANSI = m.State_ANSI
WHERE m.Year = 2023
GROUP BY s.State
ORDER BY leite_2023 DESC
LIMIT 5;


-- B. Quais períodos existem em cada ano?
--    2023 só tem JAN a MAI. Comparar o total de 2023 com anos
--    completos daria a falsa impressão de uma queda enorme.
--    Os anos fechados têm os meses e também uma linha YEAR: um SUM
--    sem filtrar Period conta a produção duas vezes.
SELECT Year, GROUP_CONCAT(DISTINCT Period) AS periodos
FROM milk_production
WHERE Year >= 2021
GROUP BY Year;


-- C. Queijo: produção anual (linhas com Period = 'YEAR')
--    Cresce todo ano desde 2017.
SELECT Year, SUM(Value) AS queijo_ano
FROM cheese_production
WHERE Period = 'YEAR'
  AND Year >= 2017
GROUP BY Year
ORDER BY Year;


-- D. Mel: produção total por ano
--    Caiu de 156,9 milhões (2019) para 125,3 milhões (2022).
--    O pico da série foi em 1987.
SELECT Year, SUM(Value) AS mel_ano
FROM honey_production
WHERE Year >= 2017
GROUP BY Year
ORDER BY Year;


-- E. Mel: os 5 maiores produtores em 2022
--    Dakota do Norte sozinha produz quase 3 vezes mais que a Califórnia.
SELECT s.State, h.Value
FROM honey_production h
JOIN state_lookup s ON s.State_ANSI = h.State_ANSI
WHERE h.Year = 2022
ORDER BY h.Value DESC
LIMIT 5;


-- F. Café: média por década (só o Havaí produz)
--    Pico nos anos 1950, colapso nos anos 1970-80 e recuperação depois.
SELECT (Year / 10) * 10 AS decada,
       ROUND(AVG(Value)) AS media_cafe
FROM coffee_production
GROUP BY decada
ORDER BY decada;


-- G. Iogurte: quantos estados reportam por ano
--    De 4 estados (2015-2018) para só 2 em 2022: os dados ficam
--    concentrados em Califórnia e Nova York.
SELECT Year, COUNT(*) AS estados, SUM(Value) AS iogurte_ano
FROM yogurt_production
WHERE Year >= 2015
GROUP BY Year
ORDER BY Year;


-- H. Qualidade: linhas sem código de estado
--    São totais agregados ("outros estados"). Precisam ser filtradas
--    ou ligadas ao state_lookup para não virarem um "estado" a mais.
SELECT 'milk'   AS tabela, COUNT(*) FROM milk_production   WHERE State_ANSI IS NULL
UNION ALL
SELECT 'cheese', COUNT(*) FROM cheese_production WHERE State_ANSI IS NULL;


-- I. Qualidade: valores suprimidos "(D)"
--    O USDA oculta o número quando ele revelaria dados de uma
--    empresa só. Esses valores não são zero.
SELECT 'cheese' AS tabela, Year, State_ANSI, Value
FROM cheese_production WHERE typeof(Value) <> 'integer'
UNION ALL
SELECT 'yogurt', Year, State_ANSI, Value
FROM yogurt_production WHERE typeof(Value) <> 'integer';
