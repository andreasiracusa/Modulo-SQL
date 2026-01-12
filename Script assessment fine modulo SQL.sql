-- Creazione tabelle di cui Product prende la FK d Category, State prende la FK da Region e Sales prende FK da Product e State

/* 
CREATE TABLE Category (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    UnitPrice DECIMAL(10,2),
    CategoryID INT,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE Region (
    RegionID INT PRIMARY KEY,
    RegionName VARCHAR(100) NOT NULL
);

CREATE TABLE State (
    StateID INT PRIMARY KEY,
    StateName VARCHAR(100) NOT NULL,
    RegionID INT,
    FOREIGN KEY (RegionID) REFERENCES Region(RegionID)
);

CREATE TABLE Sales (
    SalesID INT PRIMARY KEY,
    SalesDate DATE NOT NULL,
    SalesQuantity INT NOT NULL,
    ProductID INT,
    StateID INT,
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (StateID) REFERENCES State(StateID)
);
*/


-- Popolare i campi (fonte: ChatGPT)

/*
INSERT INTO Category (CategoryID, CategoryName) VALUES
(1, 'Bikes'),
(2, 'Clothing'),
(3, 'Accessories'),
(4, 'Toys');

INSERT INTO Product (ProductID, ProductName, UnitPrice, CategoryID) VALUES
(1, 'Bikes-100', 120.00, 1),
(2, 'Bikes-200', 150.00, 1),
(3, 'Bike Glove M', 25.00, 2),
(4, 'Bike Glove L', 30.00, 2),
(5, 'Helmet Junior', 40.00, 3),
(6, 'Helmet Senior', 50.00, 3),
(7, 'Action Figure', 20.00, 4),
(8, 'Puzzle 1000', 15.00, 4),
(9, 'Stuffed Animal', 18.00, 4);

INSERT INTO Region (RegionID, RegionName) VALUES
(1, 'WestEurope'),
(2, 'SouthEurope'),
(3, 'NorthAmerica');

INSERT INTO State (StateID, StateName, RegionID) VALUES
(1, 'France', 1),
(2, 'Germany', 1),
(3, 'Italy', 2),
(4, 'Greece', 2),
(5, 'USA', 3),
(6, 'Canada', 3);

INSERT INTO Sales (SalesID, SalesDate, SalesQuantity, ProductID, StateID) VALUES
(1, '2025-01-10', 5, 1, 1),
(2, '2025-01-12', 3, 2, 1),
(3, '2025-02-05', 10, 3, 2),
(4, '2025-02-20', 7, 4, 2),
(5, '2025-03-01', 2, 5, 3),
(6, '2025-03-15', 8, 6, 3),
(7, '2025-04-10', 12, 7, 4),
(8, '2025-04-20', 6, 8, 4),
(9, '2025-05-05', 4, 9, 5),
(10, '2025-05-18', 9, 1, 5),
(11, '2025-06-01', 15, 2, 6),
(12, '2025-06-15', 5, 3, 6),
(13, '2025-07-01', 7, 4, 1),
(14, '2025-07-10', 3, 5, 2),
(15, '2025-07-20', 8, 6, 3),
(16, '2025-08-01', 2, 7, 4),
(17, '2025-08-15', 10, 8, 5),
(18, '2025-09-05', 6, 9, 6);

*/




-- ESERCIZIO 1: determinare univocità Primary Key
/*

SELECT CategoryID, COUNT(*) AS CountPK
FROM Category
GROUP BY CategoryID
HAVING CountPK > 1;


SELECT ProductID, COUNT(*) AS CountPK
FROM Product
GROUP BY ProductID
HAVING CountPK > 1;


SELECT RegionID, COUNT(*) AS CountPK
FROM Region
GROUP BY RegionID
HAVING CountPK > 1;


SELECT StateID, COUNT(*) AS CountPK
FROM State
GROUP BY StateID
HAVING CountPK > 1;


SELECT SalesID, COUNT(*) AS CountPK
FROM Sales
GROUP BY SalesID
HAVING CountPK > 1;

*/

-- Esercizio 2: Esporre l’elenco delle transazioni indicando nel result set il codice documento, la data, il nome del prodotto, 
-- la categoria del prodotto, il nome dello stato, il nome della regione di vendita e un campo booleano valorizzato
-- in base alla condizione che siano passati più di 180 giorni dalla data vendita o meno (>180 -> True, <= 180 -> False)
/*
SELECT 
    s.SalesID AS SalesDocumentCode, 
    s.SalesDate, 
    p.ProductName, 
    c.CategoryName,
    st.StateName, 
    r.RegionName,
    DATEDIFF(CURDATE(), s.SalesDate) > 180 AS IsOlderThan180
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
JOIN State st ON s.StateID = st.StateID
JOIN Region r ON st.RegionID = r.RegionID;
*/


-- Esercizio 3:	Esporre l’elenco dei prodotti che hanno venduto, in totale, una quantità maggiore della media delle vendite realizzate nell’ultimo anno censito. 
-- (ogni valore della condizione deve risultare da una query e non deve essere inserito a mano). Nel result set devono comparire solo il codice prodotto e il totale venduto.

/*
SELECT p.ProductID, SUM(s.SalesQuantity) AS TotalSold
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
WHERE YEAR(s.SalesDate) = (SELECT MAX(YEAR(SalesDate)) FROM Sales)
GROUP BY p.ProductID
HAVING SUM(s.SalesQuantity) > (
    SELECT AVG(TotalPerProduct) 
    FROM (
        SELECT SUM(SalesQuantity) AS TotalPerProduct
        FROM Sales
        WHERE YEAR(SalesDate) = (SELECT MAX(YEAR(SalesDate)) FROM Sales)
        GROUP BY ProductID
    ) AS Sub
);
*/



-- 4)	Esporre l’elenco dei soli prodotti venduti e per ognuno di questi il fatturato totale per anno. 

/*SELECT 
    p.ProductID, 
    p.ProductName,
    YEAR(s.SalesDate) AS SaleYear,
    SUM(s.SalesQuantity * p.UnitPrice) AS TotalRevenue
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
GROUP BY p.ProductID, YEAR(s.SalesDate);
*/



-- 5)	Esporre il fatturato totale per stato per anno. Ordina il risultato per data e per fatturato decrescente.
/*
SELECT 
    st.StateName,
    YEAR(s.SalesDate) AS SaleYear,
    SUM(s.SalesQuantity * p.UnitPrice) AS TotalRevenue
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
JOIN State st ON s.StateID = st.StateID
GROUP BY st.StateName, YEAR(s.SalesDate)
ORDER BY SaleYear ASC, TotalRevenue DESC;
*/




-- 6)	Rispondere alla seguente domanda: qual è la categoria di articoli maggiormente richiesta dal mercato?
/*
SELECT 
    c.CategoryName,
    SUM(s.SalesQuantity) AS TotalSold
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
LIMIT 1;
*/



-- 7)	Rispondere alla seguente domanda: quali sono i prodotti invenduti? Proponi due approcci risolutivi differenti.
/*
SELECT p.ProductID, p.ProductName
FROM Product p
LEFT JOIN Sales s ON p.ProductID = s.ProductID
WHERE s.SalesID IS NULL;
*/
/*
SELECT ProductID, ProductName
FROM Product
WHERE ProductID NOT IN (SELECT DISTINCT ProductID FROM Sales);
*/




-- 8)	Creare una vista sui prodotti in modo tale da esporre una “versione denormalizzata” delle informazioni utili (codice prodotto, nome prodotto, nome categoria)
-- (questa ho perso più tempo ad interpretarla che a scriverla)
/*
CREATE VIEW view_Products AS
SELECT 
    p.ProductID,
    p.ProductName,
    c.CategoryName
FROM Product p
JOIN Category c ON p.CategoryID = c.CategoryID;
*/


-- 9)	Creare una vista per le informazioni geografiche
/*
CREATE VIEW view_Geo AS
SELECT 
    st.StateID,
    st.StateName,
    r.RegionID,
    r.RegionName
FROM State st
JOIN Region r ON st.RegionID = r.RegionID;
*/

-- un piccolo test per la view
SELECT * FROM view_Geo WHERE RegionName = 'WestEurope';
