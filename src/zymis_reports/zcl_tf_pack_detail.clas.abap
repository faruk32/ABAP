CLASS zcl_tf_pack_detail DEFINITION
 PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION  ztf_package_details.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_PACK_DETAIL IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zopd_pack_hd zbhead_hierar_hd .

    declare lt_pack_all table (
     client     nvarchar( 3 ),
     pack_matnr nvarchar(40),
     pack_name  nvarchar( 40 ),
     pack_type  nvarchar( 3 ),
     pack_dept  nvarchar( 40 ),
     pack_val   decimal( 13, 2 ),
     pack_dur   nvarchar( 3 ),
     cuky nvarchar( 3 )
        );

                     INSERT INTO :lt_pack_all
                    SELECT
                     opd.client as client,
                     opd.material as pack_matnr,
                     opd.materialdes as pack_name,
                    'OPD' as pack_type,
                     null as pack_dept,
                     null as pack_val,
                     null as pack_dur,
                     'INR' as cuky
                     from zopd_pack_hd as opd
                    ;


                     insert into  :lt_pack_all
                    select
                     ipd.client as client,
                     ipd.matcode as pack_matnr,
                     ipd.matdes as pack_name,
                    'IPD' as pack_type,
                     ipd.department as pack_dept,
                     ipd.netprice as pack_val,
                     ipd.nodays_stay as pack_dur,
                     'INR' as cuky
                     from zbhead_hierar_hd as ipd
                    ;
 return select * from :lt_pack_all  ;
  endmethod.
ENDCLASS.
