
------------------------------- QUESTION NO 1 ---------------------------------

SELECT top 5
    c.CustomerID,
    c.Name,
    SUM(o.TotalAmount) AS TotalSpent
FROM Customer c
JOIN salesOrder o
	ON c.CustomerID = o.CustomerID
GROUP BY 
    c.CustomerID,
    c.Name
ORDER BY 
    TotalSpent DESC
;

select top 3 * from [dbo].[SalesOrder];
select top 3 * from [dbo].[Customer];

------------------------------- QUESTION NO 2 ---------------------------------

SELECT
    s.SupplierID,
    s.Name AS SupplierName,
    COUNT(DISTINCT pod.ProductID) AS ProductCount
FROM supplier s
JOIN purchaseorder po
    ON s.SupplierID = po.SupplierID
JOIN purchaseorderdetail pod
    ON po.OrderID = pod.OrderID
GROUP BY
    s.SupplierID,
    s.Name
HAVING COUNT(DISTINCT pod.ProductID) > 10;

------------------------------- QUESTION NO 3 ---------------------------------

SELECT
    p.ProductID,
    p.Name AS ProductName,
    SUM(sod.Quantity) AS TotalOrderQuantity
FROM product p
JOIN salesorderdetail sod
    ON p.ProductID = sod.ProductID
LEFT JOIN returndetail rd
    ON p.ProductID = rd.ProductID
WHERE rd.ProductID IS NULL
GROUP BY
    p.ProductID,
    p.Name;


------------------------------ QUESTION NO 4 ---------------------------------

SELECT
    c.CategoryID,
    c.Name AS CategoryName,
    p.Name AS ProductName,
    p.Price
FROM product p
JOIN category c
    ON p.CategoryID = c.CategoryID
WHERE p.Price = (
    SELECT MAX(p2.Price)
    FROM product p2
    WHERE p2.CategoryID = p.CategoryID
);


------------------------------ QUESTION NO 5 ---------------------------------


SELECT
    so.OrderID,
    c.Name AS CustomerName,
    p.Name AS ProductName,
    cat.Name AS CategoryName,
    s.Name AS SupplierName,
    sod.Quantity
FROM salesorder so
JOIN customer c
    ON so.CustomerID = c.CustomerID
JOIN salesorderdetail sod
    ON so.OrderID = sod.OrderID
JOIN product p
    ON sod.ProductID = p.ProductID
JOIN category cat
    ON p.CategoryID = cat.CategoryID
JOIN purchaseorderdetail pod
    ON p.ProductID = pod.ProductID
JOIN purchaseorder po
    ON pod.OrderID = po.OrderID
JOIN supplier s
    ON po.SupplierID = s.SupplierID;

	------------------------------ QUESTION NO 6 ---------------------------------

SELECT
    sh.ShipmentID,
    w.WarehouseID AS WarehouseName,
    e.Name AS ManagerName,
    p.Name AS ProductName,
    sd.Quantity AS QuantityShipped,
    sh.TrackingNumber
FROM shipment sh
JOIN shipmentdetail sd
    ON sh.ShipmentID = sd.ShipmentID
JOIN product p
    ON sd.ProductID = p.ProductID
JOIN warehouse w
    ON sh.WarehouseID = w.WarehouseID
JOIN employee e
    ON w.ManagerID = e.EmployeeID;

------------------------------ QUESTION NO 7 ---------------------------------

SELECT
    CustomerID,
    CustomerName,
    OrderID,
    TotalAmount
FROM (
    SELECT
        c.CustomerID,
        c.Name AS CustomerName,
        so.OrderID,
        SUM(sod.Quantity * sod.UnitPrice) AS TotalAmount,
        RANK() OVER (
            PARTITION BY c.CustomerID
            ORDER BY SUM(sod.Quantity * sod.UnitPrice) DESC
        ) AS rnk
    FROM salesorder so
    JOIN customer c
        ON so.CustomerID = c.CustomerID
    JOIN salesorderdetail sod
        ON so.OrderID = sod.OrderID
    GROUP BY
        c.CustomerID,
        c.Name,
        so.OrderID
) ranked_orders
WHERE rnk <= 3
ORDER BY CustomerID, rnk;

------------------------------ QUESTION NO 8 ---------------------------------

SELECT
    p.ProductID,
    p.Name AS ProductName,
    so.OrderID,
    so.OrderDate,
    sod.Quantity,
    LAG(sod.Quantity) OVER (
        PARTITION BY p.ProductID
        ORDER BY so.OrderDate
    ) AS PrevQuantity,
    LEAD(sod.Quantity) OVER (
        PARTITION BY p.ProductID
        ORDER BY so.OrderDate
    ) AS NextQuantity
FROM salesorderdetail sod
JOIN salesorder so
    ON sod.OrderID = so.OrderID
JOIN product p
    ON sod.ProductID = p.ProductID
ORDER BY
    p.ProductID,
    so.OrderDate;

------------------------------ QUESTION NO 9 ---------------------------------


CREATE VIEW vw_CustomerOrderSummary AS
SELECT
    c.CustomerID,
    c.Name AS CustomerName,
    COUNT(DISTINCT so.OrderID) AS TotalOrders,
    SUM(sod.Quantity * sod.UnitPrice) AS TotalAmountSpent,
    MAX(so.OrderDate) AS LastOrderDate
FROM customer c
LEFT JOIN salesorder so
    ON c.CustomerID = so.CustomerID
LEFT JOIN salesorderdetail sod
    ON so.OrderID = sod.OrderID
GROUP BY
    c.CustomerID,
    c.Name;

select * from vw_CustomerOrderSummary;
------------------------------ QUESTION NO 10 ---------------------------------
CREATE PROCEDURE sp_GetSupplierSales
    @SupplierID INT
AS
BEGIN
    SELECT ISNULL(SUM(od.Quantity * od.UnitPrice), 0) AS TotalSales
    FROM Product p
    INNER JOIN SalesOrderDetail od ON p.ProductID = od.ProductID
    WHERE p.ProductID = @SupplierID;
END;

	select top 3 * from  sp_GetSupplierSales
    @SupplierID;