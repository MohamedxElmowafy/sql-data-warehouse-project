Drop Table If Exists bronze.crm_cust_info;

Create Table bronze.crm_cust_info(

	cst_id Int,
	cst_key nvarchar(50),
	cst_firstname nvarchar(50),
	cst_lastname nvarchar(50),
	cst_material_status nvarchar(50),
	cst_gndr nvarchar(50),
	cst_create_date Date

)

Drop Table If Exists bronze.crm_prd_info;
Create Table bronze.crm_prd_info(
	
	prd_id Int,
	prd_key nvarchar(50),
	prd_nm nvarchar(50),
	prd_cost Int,
	prd_line nvarchar(50),
	prd_start_dt Date,
	prd_end_dt Date

)

Drop Table If Exists bronze.crm_sales_details;
Create Table bronze.crm_sales_details(

	sls_order_num nvarchar(50),
	sls_prd_key nvarchar(50),
	sls_cust_id Int,
	sls_order_dt Int,
	sls_ship_date Int,
	sls_due_dt Int,
	sls_sales Int,
	sls_quantity Int,
	sls_price Int

)

Drop Table If Exists bronze.erp_cust_az_12;
Create Table bronze.erp_cust_az_12(

	cid nvarchar(50),
	bdate Date,
	gen nvarchar(50)

)

Drop Table If Exists bronze.erp_loc_a101;
Create Table bronze.erp_loc_a101(

	cid nvarchar(50),
	cntry nvarchar(50)

)

Drop Table If Exists bronze.erp_px_cat_g1v2;
Create Table bronze.erp_px_cat_g1v2(

	id nvarchar(50),
	cat nvarchar(50),
	subcat nvarchar(50),
	maintenance nvarchar(50)
)
