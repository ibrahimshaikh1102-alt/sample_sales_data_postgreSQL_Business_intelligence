drop table if exists sample_sales_data;
create table sample_sales_data(ORDERNUMBER bigint,
                  QUANTITYORDERED int,
                  PRICEEACH numeric(10,2),
                  ORDERLINENUMBER int,
                  SALES float,
				  ORDERDATE date,
				  STATUS varchar(50),
				  QTR_ID int,
				  MONTH_ID int,
				  YEAR_ID int,
				  PRODUCTLINE varchar(50),
				  MSRP int,
				  PRODUCTCODE varchar(50),
				  CUSTOMERNAME varchar(100),
				  PHONE text,
				  ADDRESSLINE1 varchar(200),
				  ADDRESSLINE2 varchar(200),
				  CITY varchar(75),
				  STATE varchar(100),
				  POSTALCODE text,
				  COUNTRY varchar(50),
				  TERRITORY varchar(50),
				  CONTACTLASTNAME varchar(50),
				  CONTACTFIRSTNAME varchar(50),
				  DEALSIZE varchar(50))

select * from sample_sales_data;

--null detecction
select 
     sum(case when ordernumber is null then 1 else 0 end) as null_ordernumber,
	 sum(case when QUANTITYORDERED is null then 1 else 0 end) as null_QUANTITYORDERED,
	 sum(case when PRICEEACH is null then 1 else 0 end) as null_PRICEEACH,
	 sum(case when ORDERLINENUMBER is null then 1 else 0 end) as null_ORDERLINENUMBER,
	 sum(case when SALES is null then 1 else 0 end) as null_SALES,
	 sum(case when ORDERDATE is null then 1 else 0 end) as null_ORDERDATE,
	 sum(case when STATUS is null then 1 else 0 end) as null_STATUS,
	 sum(case when QTR_ID is null then 1 else 0 end) as null_QTR_ID,
	 sum(case when MONTH_ID is null then 1 else 0 end) as null_MONTH_ID,
	 sum(case when YEAR_ID is null then 1 else 0 end) as null_YEAR_ID,
	 sum(case when PRODUCTLINE is null then 1 else 0 end) as null_PRODUCTLINE,
	 sum(case when MSRP is null then 1 else 0 end) as null_MSRP,
	 sum(case when PRODUCTCODE is null then 1 else 0 end) as null_PRODUCTCODE,
	 sum(case when CUSTOMERNAME is null then 1 else 0 end) as null_CUSTOMERNAME,
	 sum(case when PHONE is null then 1 else 0 end) as null_PHONE,
	 sum(case when ADDRESSLINE1 is null then 1 else 0 end) as null_ADDRESSLINE1,
	 --sum(case when ADDRESSLINE2 is null then 1 else 0 end) as null_ADDRESSLINE2,
	 sum(case when CITY is null then 1 else 0 end) as null_CITY,
	 sum(case when STATE is null then 1 else 0 end) as null_STATE,
	 sum(case when POSTALCODE is null then 1 else 0 end) as null_POSTALCODE,
	 sum(case when COUNTRY is null then 1 else 0 end) as null_COUNTRY,
	 sum(case when TERRITORY is null then 1 else 0 end) as null_TERRITORY,
	 sum(case when CONTACTLASTNAME is null then 1 else 0 end) as null_CONTACTLASTNAME,
	 sum(case when CONTACTFIRSTNAME is null then 1 else 0 end) as null_CONTACTFIRSTNAME,
	 sum(case when DEALSIZE is null then 1 else 0 end) as null_DEALSIZE
from sample_sales_data

--duplicate detection--no duplicates 
select ORDERNUMBER,QUANTITYORDERED,PRICEEACH,ORDERLINENUMBER,
       SALES,ORDERDATE,STATUS,QTR_ID,MONTH_ID,YEAR_ID,PRODUCTLINE,
	   MSRP,PRODUCTCODE,CUSTOMERNAME,PHONE,ADDRESSLINE1,
	   CITY,STATE,POSTALCODE,COUNTRY,TERRITORY,CONTACTLASTNAME,
	   CONTACTFIRSTNAME,DEALSIZE,count(*) as CNT 
from sample_sales_data
group by  ORDERNUMBER,QUANTITYORDERED,PRICEEACH,ORDERLINENUMBER,
       SALES,ORDERDATE,STATUS,QTR_ID,MONTH_ID,YEAR_ID,PRODUCTLINE,
	   MSRP,PRODUCTCODE,CUSTOMERNAME,PHONE,ADDRESSLINE1,
	   CITY,STATE,POSTALCODE,COUNTRY,TERRITORY,CONTACTLASTNAME,
	   CONTACTFIRSTNAME,DEALSIZE
having count(*) > 1
---------------------------------------
alter table sample_sales_data
drop column ADDRESSLINE2
-----------------------------------------
select distinct territory 
from sample_sales_data

update sample_sales_data
set TERRITORY = 'AMER'
where TERRITORY = 'NA'
--------------------------------------
select distinct STATE 
from sample_sales_data

update sample_sales_data
set STATE = 'Other'
where STATE IS NULL
---------------------------------------
update sample_sales_data
set POSTALCODE = 111111
where POSTALCODE  IS NULL
---------------------------------------
select concat(CONTACTLASTNAME,' ',CONTACTFIRSTNAME) as name 
from sample_sales_data
select CONTACTLASTNAME || ' ' || CONTACTFIRSTNAME as name
from sample_sales_data
--------------------------------------------------------
--Star schema 
drop table if exists dim_deal_type;
create table dim_deal_type(deal_size_id serial primary key,
                           DEALSIZE varchar(50))

drop table if exists dim_location;
create table dim_location(location_id serial primary key,
                          CITY varchar(75),
				          STATE varchar(100),
                          COUNTRY varchar(50),
				          TERRITORY varchar(50))

drop table if exists dim_product;
create table dim_product(product_id serial primary key,
                         MSRP int,
                         PRODUCTLINE varchar(50),
                         PRODUCTCODE varchar(50))

drop table if exists dim_status;
create table dim_status(status_id serial primary key,
                        STATUS varchar(50))
						
drop table if exists dim_cust_details;
create table dim_cust_details(cust_id serial primary key,
                              CUSTOMERNAME varchar(100),
                              PHONE text,
                              ADDRESSLINE1 varchar(200),
                              CONTACTLASTNAME varchar(50),
                              CONTACTFIRSTNAME varchar(50))

drop table if exists dim_date;
create table dim_date(date_id serial primary key,
                      ORDERDATE date,
                      QTR_ID int,
                      MONTH_ID int,
					  month_name varchar(50),
                      YEAR_ID int)

drop table if exists fact_table;
create table fact_table( order_id serial primary key,
 
                         ORDERNUMBER bigint,
                         QUANTITYORDERED int,
                         PRICEEACH numeric(10,2),
                         ORDERLINENUMBER int,
                         SALES float, 

						 deal_size_id int ,
                         location_id int ,
                         product_id int ,
                         status_id int ,
                         cust_id int ,
                         date_id int ,

						 foreign key (deal_size_id) references dim_deal_type (deal_size_id),
						 foreign key (location_id) references dim_location (location_id),
						 foreign key (product_id) references dim_product (product_id),
						 foreign key (status_id ) references dim_status (status_id ),
						 foreign key (cust_id) references dim_cust_details (cust_id),
						 foreign key (date_id) references dim_date (date_id)
						 )

--insertion of data into star schema
insert into dim_deal_type(DEALSIZE)
select distinct DEALSIZE
from sample_sales_data

insert into dim_location(CITY ,STATE,COUNTRY ,TERRITORY)
select distinct CITY ,STATE,COUNTRY ,TERRITORY
from sample_sales_data

insert into dim_product(MSRP,PRODUCTLINE,PRODUCTCODE)
select distinct MSRP,PRODUCTLINE,PRODUCTCODE
from sample_sales_data

insert into dim_status(STATUS)
select distinct STATUS
from sample_sales_data

insert into dim_cust_details(CUSTOMERNAME,PHONE,ADDRESSLINE1,CONTACTLASTNAME,CONTACTFIRSTNAME )
select distinct CUSTOMERNAME,PHONE,ADDRESSLINE1,CONTACTLASTNAME,CONTACTFIRSTNAME
from sample_sales_data

insert into dim_date( ORDERDATE,QTR_ID,MONTH_ID,month_name,YEAR_ID)
select distinct 
            ORDERDATE,QTR_ID,MONTH_ID,
			To_char(ORDERDATE,'month') as month_name,YEAR_ID
from sample_sales_data
-------------------------------------------------------
select * from dim_deal_type
select * from dim_location
select * from dim_product
select * from dim_status
select * from dim_cust_details
select * from dim_date
--------------------------------------------------------
insert into fact_table(ORDERNUMBER ,QUANTITYORDERED ,PRICEEACH ,ORDERLINENUMBER ,SALES,
                      deal_size_id ,location_id ,product_id ,status_id,cust_id,date_id )
select 
      ssd.ORDERNUMBER ,ssd.QUANTITYORDERED ,ssd.PRICEEACH ,ssd.ORDERLINENUMBER ,ssd.SALES,
      ddt.deal_size_id ,dl.location_id ,dp.product_id ,ds.status_id,dc.cust_id,dd.date_id
from sample_sales_data ssd
     join dim_deal_type ddt
	 on ssd.DEALSIZE=ddt.DEALSIZE

	 join dim_location dl
	 on ssd.CITY =dl.CITY 
	 and ssd.STATE=dl.STATE
	 and ssd.COUNTRY =dl.COUNTRY
	 and ssd.TERRITORY =dl.TERRITORY

	 join dim_product dp
	 on ssd. MSRP=dp.MSRP

	 join dim_status ds
	 on ssd.STATUS=ds.STATUS

	 join dim_cust_details dc
	 on ssd.CUSTOMERNAME=dc.CUSTOMERNAME

	 join dim_date dd
	 on ssd.ORDERDATE=dd.ORDERDATE
----------------------------------------------------------
--Ready for further KPI tracking.

select sum(sales)
from sample_sales_data

select sum(sales)
from fact_table



