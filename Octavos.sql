SELECT E.Id, P1.Pais AS Equipo1, E.Goles1, P2.Pais AS Equipo2, E.Goles2, F.Fase
FROM Encuentro E
JOIN Pais P1 ON E.IdPais1 = P1.Id
JOIN Pais P2 ON E.IdPais2 = P2.Id
JOIN Fase F ON E.IdFase = F.Id
WHERE E.IdFase = 2; -- Octavos

--	Encuentro de los octavos