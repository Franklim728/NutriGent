-- NutriGent: modelo de base de datos (PostgreSQL 15 o superior)

CREATE TABLE ingrediente (
    id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre_en       VARCHAR(80)  NOT NULL UNIQUE,   -- nombre en TheMealDB
    nombre_es       VARCHAR(80),                    -- diccionario propio
    fdc_id          INTEGER,                        -- identificador en USDA FoodData Central
    kcal_100g       NUMERIC(6,2) CHECK (kcal_100g >= 0),
    proteinas_100g  NUMERIC(6,2) CHECK (proteinas_100g >= 0),
    grasas_100g     NUMERIC(6,2) CHECK (grasas_100g >= 0),
    hidratos_100g   NUMERIC(6,2) CHECK (hidratos_100g >= 0),
    actualizado_en  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE receta (
    id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_mealdb       INTEGER      NOT NULL UNIQUE,
    nombre          VARCHAR(150) NOT NULL,
    categoria       VARCHAR(50),
    instrucciones   TEXT         NOT NULL,
    imagen_url      VARCHAR(255),
    raciones        SMALLINT     NOT NULL DEFAULT 4 CHECK (raciones > 0), -- TheMealDB no da este dato
    actualizado_en  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE receta_ingrediente (
    receta_id       INTEGER      NOT NULL REFERENCES receta (id) ON DELETE CASCADE,
    posicion        SMALLINT     NOT NULL CHECK (posicion > 0),
    ingrediente_id  INTEGER      NOT NULL REFERENCES ingrediente (id),
    medida_original VARCHAR(80),                    -- texto de la API, por ejemplo "1 cup"
    gramos          NUMERIC(8,2) CHECK (gramos >= 0), -- NULL si no se ha podido convertir
    PRIMARY KEY (receta_id, posicion)
);

CREATE INDEX idx_receta_ingrediente_ingrediente ON receta_ingrediente (ingrediente_id);

CREATE TABLE equivalencia (
    id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ingrediente_id  INTEGER      REFERENCES ingrediente (id) ON DELETE CASCADE, -- NULL: vale para todos
    medida          VARCHAR(30)  NOT NULL,          -- cup, tbsp, clove...
    gramos          NUMERIC(8,2) NOT NULL CHECK (gramos > 0),
    UNIQUE NULLS NOT DISTINCT (ingrediente_id, medida)
);

-- Valores por ración y número de ingredientes que no se han podido calcular
CREATE VIEW nutricion_receta AS
SELECT r.id AS receta_id,
       ROUND(SUM(ri.gramos * i.kcal_100g      / 100) / r.raciones, 1) AS kcal,
       ROUND(SUM(ri.gramos * i.proteinas_100g / 100) / r.raciones, 1) AS proteinas,
       ROUND(SUM(ri.gramos * i.grasas_100g    / 100) / r.raciones, 1) AS grasas,
       ROUND(SUM(ri.gramos * i.hidratos_100g  / 100) / r.raciones, 1) AS hidratos,
       COUNT(*) FILTER (WHERE ri.gramos IS NULL OR i.kcal_100g IS NULL) AS sin_calcular
FROM receta r
JOIN receta_ingrediente ri ON ri.receta_id = r.id
JOIN ingrediente i         ON i.id = ri.ingrediente_id
GROUP BY r.id, r.raciones;
