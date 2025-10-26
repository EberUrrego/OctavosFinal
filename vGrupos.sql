CREATE OR ALTER VIEW vGrupos
AS
SELECT 
    G.IdCampeonato, 
    C.Campeonato,
    C.IdPais AS IdPaisOrganizador, 
    P.Pais AS PaisOrganizador,
    G.Id, 
    G.Grupo,
    GP.IdPais, 
    PG.Pais
FROM Grupo G
JOIN Campeonato C ON G.IdCampeonato = C.Id
JOIN Pais P ON C.IdPais = P.Id
LEFT JOIN GrupoPais GP ON GP.IdGrupo = G.Id
LEFT JOIN Pais PG ON GP.IdPais = PG.Id
GO
