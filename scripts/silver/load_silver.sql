
Create or Alter Procedure silver.load_silver as
Begin
/*Clean bronze.crm_cust_info and load it to it's silver layer*/
Truncate Table silver.crm_cust_info;
Insert Into silver.crm_cust_info(
	cst_id,
	cst_key,
	cst_firstname,
	cst_lastname,
	cst_material_status,
	cst_gndr,
	cst_create_date
)
Select cst_id,cst_key,Trim(cst_firstname) as cst_firstname
,Trim(cst_lastname) as cst_lastname,
Case When Trim(cst_material_status) = 'S' Then 'Single'
When Trim(cst_material_status) = 'M' Then 'Married'
Else 'n/a'End cst_material_status,
Case When Trim(cst_gndr) = 'M' Then 'Male'
When Trim(cst_gndr) = 'F' Then 'Female'
Else 'n/a' End cst_gndr,
cst_create_date
From(
Select *, Row_number() over (partition by cst_id order by cst_create_date desc) as flag_test
From bronze.crm_cust_info
where cst_id is not null ) t
Where flag_test = 1

/*Clean bronze.crm_prd_info and Load it into it's silver layer*/
Truncate Table silver.crm_prd_info;
Insert into silver.crm_prd_info(
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
)
SELECT
    prd_id,
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
    SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
    prd_nm,
    ISNULL(prd_cost, 0) AS prd_cost,

    CASE
        WHEN prd_line = 'M' THEN 'Mountain'
        WHEN prd_line = 'R' THEN 'Road'
        WHEN prd_line = 'S' THEN 'Other Sales'
        WHEN prd_line = 'T' THEN 'Touring'
        ELSE 'n/a'
    END AS prd_line,

    CAST(prd_start_dt AS DATE) AS prd_start_dt,

    CAST(
        DATEADD(
            DAY,
            -1,
            LEAD(prd_start_dt) OVER (
                PARTITION BY prd_key
                ORDER BY prd_start_dt
            )
        ) AS DATE
    ) AS prd_end_dt

FROM bronze.crm_prd_info;

/*Clean bronze.crm_salse_details and load it into it's silver layer*/
Truncate Table silver.crm_sales_details;
Insert Into silver.crm_sales_details(
    sls_order_num,
    sls_prd_key,
    sls_cust_id,
    sls_order_dt,
    sls_ship_date,
    sls_due_dt,
    sls_sales,
    sls_quantity,
    sls_price
)
SELECT
    sls_order_num,
    sls_prd_key,
    sls_cust_id,
    CASE
        WHEN sls_order_dt = 0
          OR LEN(CAST(sls_order_dt AS VARCHAR)) != 8
        THEN NULL
        ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
    END AS sls_order_dt,
    CASE
        WHEN sls_ship_date = 0
          OR LEN(CAST(sls_ship_date AS VARCHAR)) != 8
        THEN NULL
        ELSE CAST(CAST(sls_ship_date AS VARCHAR(8)) AS DATE)
    END AS sls_ship_date,

    CASE
        WHEN sls_due_dt = 0
          OR LEN(CAST(sls_due_dt AS VARCHAR)) != 8
        THEN NULL
        ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
    END AS sls_due_dt,
    Case when sls_sales is null or sls_sales <= 0 or sls_sales != sls_quantity * ABS(sls_price)
    Then sls_quantity * ABS(sls_price)
    Else sls_sales
    End as sls_sales,
    sls_quantity,
    Case When sls_price <= 0 or sls_price is null 
    Then sls_sales / NULLIF(sls_quantity,0)
    Else sls_price
    End as sls_price

FROM bronze.crm_sales_details;

/*Clean bronze.erp_cust_az_12 and Load it into it's silver layer*/
Truncate Table silver.erp_cust_az_12;
Insert Into silver.erp_cust_az_12(
	cid,
	bdate,
	gen
)
Select
Case When cid Like 'NAS%' Then Substring(cid,4,Len(cid)) 
else cid 
End as cid,
Case When bdate > GETDATE() Then Null 
else bdate
End as bdate,
Case When TRIM(gen) in ('F','Female') then 'Female'
When TRIM(gen) in ('M','Male') then 'Male'
Else 'n/a'
End as gen


From bronze.erp_cust_az_12

/*Clean bronze.erp_loc_a101 and Load it into it's silver layer*/
Truncate Table silver.erp_loc_a101;
Insert Into silver.erp_loc_a101(
Cid,
cntry
)
Select Replace(cid,'-','') cid,
Case When TRIM(cntry) = 'DE' Then 'Germany' 
When TRIM(cntry) in ('USA','United States') Then 'United States'
When TRIM(cntry) = '' or cntry = null Then 'n/a'
Else Trim(cntry)
End As cntry
From bronze.erp_loc_a101

/*Clean bronze.erp_px_cat_g1v2 and load i into it's silver layer*/
Truncate Table silver.erp_px_cat_g1v2;
Insert Into silver.erp_px_cat_g1v2(id,cat,subcat,maintenance) 
Select id,cat,subcat,maintenance
From bronze.erp_px_cat_g1v2
End

SELECT *
FROM sys.schemas
WHERE name = 'silver';
