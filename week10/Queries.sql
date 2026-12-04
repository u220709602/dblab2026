-- Week 10: Queries (company_db üzerinde)
USE company;

# 1) Shows the customer locations.
SELECT CustomerName, Address, City, PostalCode, Country
FROM Customers
ORDER BY Country, City;

# 2) Total quantity ordered for each product.
SELECT p.ProductID, p.ProductName, SUM(od.Quantity) AS TotalQuantity
FROM Products p
JOIN OrderDetails od ON od.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalQuantity DESC;

# 3) Countries With the Most Customers.
SELECT Country, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY Country
ORDER BY CustomerCount DESC;

-- Sadece en çok müşterisi olan ülke(ler):
SELECT Country, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY Country
HAVING COUNT(*) = (
    SELECT MAX(cnt)
    FROM (SELECT COUNT(*) AS cnt FROM Customers GROUP BY Country) AS t
);

# 4) Orders with Shipper Information.
SELECT o.OrderID, o.OrderDate, c.CustomerName, s.ShipperID, s.ShipperName, s.Phone
FROM Orders o
JOIN Shippers s  ON s.ShipperID = o.ShipperID
JOIN Customers c ON c.CustomerID = o.CustomerID
ORDER BY o.OrderID;
