-- Estrutura das tabelas (SQLite)
-- Dados: USDA NASS, produção agrícola por estado dos EUA.

CREATE TABLE milk_production (
    Year         INTEGER,
    Period       TEXT,
    Geo_Level    TEXT,
    State_ANSI   INTEGER,
    Commodity_ID INTEGER,
    Domain       TEXT,
    Value        INTEGER
);

CREATE TABLE cheese_production (
    Year         INTEGER,
    Period       TEXT,
    Geo_Level    TEXT,
    State_ANSI   INTEGER,
    Commodity_ID INTEGER,
    Domain       TEXT,
    Value        INTEGER
);

CREATE TABLE coffee_production (
    Year         INTEGER,
    Period       TEXT,
    Geo_Level    TEXT,
    State_ANSI   INTEGER,
    Commodity_ID INTEGER,
    Value        INTEGER
);

CREATE TABLE honey_production (
    Year         INTEGER,
    Geo_Level    TEXT,
    State_ANSI   INTEGER,
    Commodity_ID INTEGER,
    Value        INTEGER
);

CREATE TABLE yogurt_production (
    Year         INTEGER,
    Period       TEXT,
    Geo_Level    TEXT,
    State_ANSI   INTEGER,
    Commodity_ID INTEGER,
    Domain       TEXT,
    Value        INTEGER
);

CREATE TABLE state_lookup (
    State      TEXT,
    State_ANSI INTEGER
);
