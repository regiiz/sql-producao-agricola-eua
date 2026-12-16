-- Perguntas de negócio respondidas com SQL
-- Cada bloco traz a pergunta, a consulta e o resultado obtido.


-- 1. Produção total de leite em 2023 (relatório anual)
--    Resultado: 91812000000
SELECT SUM(Value) AS total_leite_2023
FROM milk_production
WHERE Year = 2023;


-- 2. Estados com produção de queijo acima de 100 milhões em abril de 2023
--    (foco do marketing do Departamento de Queijo)
--    Resultado: 2 estados, Wisconsin e Califórnia.
--    O JOIN com state_lookup descarta a linha agregada sem código de estado.
SELECT s.State, c.Value
FROM cheese_production c
JOIN state_lookup s ON s.State_ANSI = c.State_ANSI
WHERE c.Year = 2023
  AND c.Period = 'APR'
  AND c.Value > 100000000
ORDER BY c.Value DESC;


-- 3. Produção total de café em 2011
--    Resultado: 7600000
SELECT SUM(Value) AS total_cafe_2011
FROM coffee_production
WHERE Year = 2011;


-- 4. Produção média de mel em 2022 (reunião com o Honey Council)
--    Resultado: 3133275
SELECT AVG(Value) AS media_mel_2022
FROM honey_production
WHERE Year = 2022;


-- 5. Lista de estados com seus códigos ANSI
--    Exemplo: Flórida = 12
SELECT State, State_ANSI
FROM state_lookup
ORDER BY State;


-- 6. Todos os estados com a produção de queijo de abril de 2023,
--    inclusive os que não produziram (aparecem com NULL)
--    Exemplo: New Jersey = 4889000; Delaware = NULL (não produziu)
SELECT s.State, c.Value AS queijo_abr_2023
FROM state_lookup s
LEFT JOIN cheese_production c
       ON s.State_ANSI = c.State_ANSI
      AND c.Year = 2023
      AND c.Period = 'APR'
ORDER BY s.State;


-- 7. Produção total de iogurte em 2022 dos estados que também
--    têm produção de queijo em 2023 (planejamento da Dairy Division)
--    Resultado: 1171095000
SELECT SUM(y.Value) AS total_iogurte_2022
FROM yogurt_production y
WHERE y.Year = 2022
  AND y.State_ANSI IN (
        SELECT DISTINCT State_ANSI
        FROM cheese_production
        WHERE Year = 2023
  );


-- 8. Estados do state_lookup sem registro de leite em 2023
--    Resultado: 26 estados
SELECT s.State
FROM state_lookup s
WHERE s.State_ANSI NOT IN (
        SELECT DISTINCT State_ANSI
        FROM milk_production
        WHERE Year = 2023
          AND State_ANSI IS NOT NULL
)
ORDER BY s.State;


-- 9. Produção média de café nos anos em que algum estado
--    produziu mais de 1 milhão de mel
--    Resultado: 6426666.67
--    A subconsulta com IN conta cada ano uma vez só. Um JOIN direto
--    repetiria o mesmo ano para cada estado e distorceria a média.
SELECT AVG(Value) AS media_cafe
FROM coffee_production
WHERE Year IN (
        SELECT DISTINCT Year
        FROM honey_production
        WHERE Value > 1000000
);
