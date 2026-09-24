CREATE PROCEDURE usp_LoadStoreCredit
AS

BEGIN 

WITH GroupedSales AS
(
    SELECT
        s.StoreID,
        s.ItemID,
        s.CaseID,
        s.TransactionDate,
        SUM(s.Quantity) AS TotalQuantity,
        SUM(s.TotalBillAmount) as TotalBillAmount
    FROM dbo.Sales s
    GROUP BY
        s.StoreID,
        s.ItemID,
        s.CaseID,
        s.TransactionDate
)

    INSERT INTO dbo.DealStoreCredit
    (
        StoreID, 
        ItemID, 
        CaseID, 
        CreditAmount, 
        CreatedDate, 
        CreatedBy, 
        CreatedProgram
    )
    SELECT
        gs.StoreID,
        gs.ItemID,
        gs.CaseID,
        ISNULL(gs.TotalQuantity * d.DiscountAmount, 0) AS CreditAmount,
        GETDATE(),
        SUSER_SNAME(),
        'StoreCreditLoadJob'
    FROM GroupedSales gs
    JOIN dbo.Deals d
        ON gs.CaseID = d.CaseID
        AND gs.ItemID = d.ItemID
        AND gs.StoreID = d.StoreID
    JOIN dbo.Store st
        ON gs.StoreID = st.StoreID
    JOIN dbo.ItemLocation il
        ON gs.ItemID = il.ItemID
        AND gs.StoreID = il.StoreID
    WHERE 
        st.Store_Status = 'open'
        AND gs.TransactionDate BETWEEN d.DealStartDate AND d.DealEndDate
        AND (
                gs.TotalQuantity * d.DiscountAmount +
                ISNULL(
                    (
                        SELECT SUM(sc.CreditAmount)
                        FROM dbo.DealStoreCredit sc
                        WHERE sc.StoreID = gs.StoreID
                        AND sc.ItemID = gs.ItemID
                        AND sc.CaseID = gs.CaseID
                        AND MONTH(sc.CreatedDate) = MONTH(gs.TransactionDate)
                        AND YEAR(sc.CreatedDate) = YEAR(gs.TransactionDate)
                    ), 0
                )
            ) <= d.MaxAmountMonthly;

    END