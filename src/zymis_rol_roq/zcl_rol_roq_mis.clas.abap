CLASS zcl_rol_roq_mis DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    CLASS-METHODS get_data
        FOR TABLE FUNCTION ztf_rol_roq_mis .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ROL_ROQ_MIS IMPLEMENTATION.


  METHOD get_data  BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT  OPTIONS  READ-ONLY
                   USING zphar_mole_group zc_i_materialdocumentitem_2.

    declare lv_sysdate date = current_date;
    declare lv_before_date date = add_months(lv_sysdate, -3);

    declare lt_rol_roq table (
            client           nvarchar(3),
            material         nvarchar(10),
            material_des     nvarchar(120),
            material_type    nvarchar(10),
            quan             nvarchar(3),
            cuky             decimal(13,2),
            drugtype         nvarchar(40),
            leadtime         decimal(13,2),
            orderingcost     decimal(13,2),
            quantity         decimal(13,2),
            tot_cost         decimal(10,2),
            unit_cost        decimal(10,2),
            daliy_avg        nvarchar(10),
            reorder_lvl      nvarchar(10),
            eoq              nvarchar(8),
            eoq_check        decimal(10,2),
            roq_check        decimal(10,2),
            roq              decimal(10,2),
            storage          nvarchar(4)
    );
    RETURN
    select  mole.client as client,
            matnr  as material,
            maktx as material_des,
            productstatus as material_type,
            null as quan,
            null as cuky,
            drugtype as drugtype,
            leadtime as leadtime,
            orderingcost as orderingcost,
*            SUM (mat_stock.TotalStockQty) as stock,
*            SUM(mat_doc.quantityinentryunit) as quantity,
*            sum(mat_doc.totalgoodsmvtamtincccrcy ) as tot_cost,
            case
            when coalesce(sum(mat_doc.quantityinentryunit), 0) = 0 THEN 0
            ELSE sum(mat_doc.quantityinentryunit)
            END as quantity,
            CASE
            when coalesce(sum(mat_doc.totalgoodsmvtamtincccrcy ), 0) = 0 THEN 0
            ELSE sum(mat_doc.totalgoodsmvtamtincccrcy )
            end as tot_cost,
            case
            when coalesce(sum(mat_doc.quantityinentryunit), 0) = 0
            THEN 0
            ELSE
            coalesce(sum(mat_doc.totalgoodsmvtamtincccrcy ), 0)
            / sum(mat_doc.quantityinentryunit)
            END as unit_cost,
            sum(mat_doc.quantityinentryunit) / 180 as daliy_avg,
            ( sum(mat_doc.quantityinentryunit) / 180 ) * leadtime as reorder_lvl,

            case
            when nullif( (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit)  )* 0.03, 0) IS NULL THEN 0                 -- avoid divide-by-zero
            ELSE CAST(
            sqrt(
                (2*2* coalesce( ( SUM(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                )
            AS decimal(18,6))
            END AS eoq,

            case
            when coalesce( ( sqrt(
                (2*2* coalesce( ( SUM(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                ) ), 0) < 1
            THEN 1
            ELSE
            sqrt(
                (2*2* coalesce( ( SUM(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                ) END AS eoq_check,

            case
            when sqrt(
                (2*2* coalesce( ( SUM(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                ) > (2 * (SUM(mat_doc.quantityinentryunit)) )
            THEN sum(mat_doc.quantityinentryunit)
            ELSE
            sqrt(
                (2*2* coalesce( ( sum(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                ) END AS roq_check,

            case
            when sqrt(
                (2*2* coalesce( ( SUM(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                )  > 10000
            THEN 10000
            ELSE
            sqrt(
                (2*2* coalesce( ( SUM(mat_doc.quantityinentryunit) ), 0) * coalesce(orderingcost, 0))
                 / nullif(  (sum(mat_doc.totalgoodsmvtamtincccrcy ) / sum(mat_doc.quantityinentryunit) ) * 0.03, 0)
                )  END AS roq,
             mat_doc.StorageLocation as storage

            from zphar_mole_group as mole
            full outer join zc_i_materialdocumentitem_2  as mat_doc
            on mat_doc.material = mole.matnr
            where ( mat_doc.StorageLocation = 'KLIP' or mat_doc.StorageLocation = 'KLOP' or mat_doc.StorageLocation = 'KGOT'
            or mat_doc.StorageLocation = 'CTVS' or mat_doc.StorageLocation = 'CLAB' )
            and mat_doc.PostingDate between lv_before_date and  lv_sysdate
*            sum( menge ) as quantity
            group by mole.client, mole.matnr, mole.maktx, mole.productstatus,mole.drugtype, mole.leadtime, mole.orderingcost, mat_doc.StorageLocation ;

*            result_set = select
*             (mole.matnr)  as material,
*            from :mole as m;

*             return select * from :lt_rol_roq;

  endmethod.
ENDCLASS.
