USE CampeonatosFIFA
GO

CREATE OR ALTER PROCEDURE spGenerarEncuentrosSiguienteFase
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IdFaseGrupos INT = 1,  -- Fase actual
            @IdFaseOctavos INT = 2, -- Fase siguiente
            @IdEstadioPredeterminado INT = 0; -- Estadio por defecto

    PRINT 'Generando encuentros de la siguiente fase (octavos de final)...';

 
    -- Calcula puntos por país en fase de grupos

    ;WITH PuntosPorPais AS (
        SELECT 
            GP.IdGrupo,
            G.IdCampeonato,
            GP.IdPais,
            SUM(
                CASE 
                    WHEN (E.IdPais1 = GP.IdPais AND E.Goles1 > E.Goles2)
                      OR (E.IdPais2 = GP.IdPais AND E.Goles2 > E.Goles1) THEN 3
                    WHEN E.Goles1 = E.Goles2 THEN 1
                    ELSE 0
                END
            ) AS Puntos
        FROM GrupoPais GP
        JOIN Grupo G ON G.Id = GP.IdGrupo
        JOIN Encuentro E 
             ON (E.IdPais1 = GP.IdPais OR E.IdPais2 = GP.IdPais)
            AND E.IdFase = @IdFaseGrupos
            AND E.IdCampeonato = G.IdCampeonato
        GROUP BY GP.IdGrupo, G.IdCampeonato, GP.IdPais
    ),
  
    --  Determinar posiciones (1° y 2°) en cada grupo
   
    Clasificados AS (
        SELECT 
            P.IdGrupo,
            P.IdCampeonato,
            P.IdPais,
            P.Puntos,
            ROW_NUMBER() OVER (
                PARTITION BY P.IdGrupo 
                ORDER BY P.Puntos DESC, P.IdPais ASC
            ) AS Posicion
        FROM PuntosPorPais P
    ),
    Top2 AS (
        SELECT * FROM Clasificados WHERE Posicion <= 2
    )
    
    -- 3Genera emparejamientos entre grupos consecutivos (A-B, C-D, etc.)
    
    INSERT INTO Encuentro (IdPais1, IdPais2, IdFase, IdCampeonato, IdEstadio)
    SELECT 
        G1_1.IdPais AS IdPais1,  -- 1° del grupo impar (A, C, E)
        G2_2.IdPais AS IdPais2,  -- 2° del grupo siguiente (B, D, F)
        @IdFaseOctavos AS IdFase,
        G1_1.IdCampeonato,
        @IdEstadioPredeterminado AS IdEstadio
    FROM Top2 G1_1
    JOIN Top2 G2_2 
        ON G2_2.IdGrupo = G1_1.IdGrupo + 1  -- grupos consecutivos
       AND G1_1.Posicion = 1
       AND G2_2.Posicion = 2

    UNION ALL

    SELECT 
        G1_2.IdPais AS IdPais1,  -- 2° del grupo impar
        G2_1.IdPais AS IdPais2,  -- 1° del grupo siguiente
        @IdFaseOctavos AS IdFase,
        G1_2.IdCampeonato,
        @IdEstadioPredeterminado AS IdEstadio
    FROM Top2 G1_2
    JOIN Top2 G2_1 
        ON G2_1.IdGrupo = G1_2.IdGrupo + 1
       AND G1_2.Posicion = 2
       AND G2_1.Posicion = 1;

    PRINT '✅ Encuentros de octavos generados correctamente.';
END
GO
