CLASS zcl_tf_pat_area DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION  ztf_patient_area.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_PAT_AREA IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zpatient_reg zopd_bill zipd_adm.

    declare lt_pat_all table (
    client        nvarchar( 3 ),
    customerid    nvarchar( 10 ),
    opd_ipd_id    nvarchar( 10 ),
    payeruhid     nvarchar( 10 ),
    bill_date     nvarchar( 8 ),
    patient_type  nvarchar( 3 ),
    pin_code      nvarchar( 6 ),
    location      nvarchar( 8 ) );

    INSERT INTO :lt_pat_all
    SELECT
    opd.client as client,
    opd.patient_id as customerid,
    opd.opd_bill as opd_ipd_id,
    opd.payeruhid as payeruhid,
    opd.zdate as bill_date,
    'OPD' as patient_type,
    pat.zpin_code as pin_code,
    pat.zloc_detl as location
    from zopd_bill as opd
     inner join  zpatient_reg as pat
     on opd.patient_id = pat.customerid;
*     where opd.patient_id != null ;

     insert into :lt_pat_all
    select
    ipd.mandt as client,
    ipd.patient_id as customerid,
    ipd.adm_id as opd_ipd_id,
    ipd.payerid as payeruhid,
    ipd.adm_date as bill_date,
    'IPD' as patient_type,
    pat.zpin_code as pin_code,
    pat.zloc_detl as location
    from zipd_adm as ipd
     inner join  zpatient_reg as pat
     on ipd.patient_id = pat.customerid;
*     where ipd.patient_id != null ;

 return select * from :lt_pat_all  ;

  endmethod.
ENDCLASS.
