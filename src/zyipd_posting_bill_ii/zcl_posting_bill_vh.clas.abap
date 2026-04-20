CLASS zcl_posting_bill_vh DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: fetch_data FOR TABLE FUNCTION  ztf_ipd_posting_bill_vh.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_POSTING_BILL_VH IMPLEMENTATION.


  METHOD fetch_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zipd_spr zipd_spr_item zpharmacy_bill zphr_drug_itm.
    declare lt_all_subbill table(
    client        nvarchar(3),
    admid         nvarchar(10),
    patientid     nvarchar(10),
    subbillno     nvarchar(20),
    subbillitemno nvarchar(20),
    subbilltype   nvarchar(4),
    mat_des       nvarchar( 40 ),
    matnr         nvarchar( 40 ),
    zdate          nvarchar(8)  )  ;

    insert into  :lt_all_subbill
  select
  sprhd.client as client,
  sprhd.adm_id as admid,
  sprhd.patientid as patientid,
  spritm.sprno as subbillno,
  spritm.slno as subbillitemno,
*  ( (select max( slno ) from zipd_spr_item where adm_id = sprhd.adm_id and patientid = sprhd.patientid
*  and zdate = sprhd.zdate) + 1 ) as subbillitemno,
  'SPRE' as subbiltype,
  spritm.sarvpackage as mat_des,
  spritm.matnr as matnr,
  sprhd.zdate as zdate
  from zipd_spr as sprhd
  inner join  zipd_spr_item as spritm
     on sprhd.sprno = spritm.sprno
     and sprhd.patientid = spritm.patientid
     and sprhd.adm_id = spritm.adm_id
     and sprhd.zdate = spritm.zdate
    ;

    insert into  :lt_all_subbill
  select
  pharhd.client as client,
  pharhd.zipd_patient_id as admid,
  pharhd.zpatient_id as patientid,
  pharhd.zphar_bill_no as subbillno,
  phritm.itm_no as subbillitemno,
*  ( (SELECT MAX( itm_no ) FROM zphr_drug_itm WHERE adm_id = pharhd.adm_id and zpatient_id = pharhd.zpatient_id
*  and stlocation = pharhd.stlocation and zphar_bill_no = pharhd.zphar_bill_no) + 1 ) as subbillitemno,
  'PHAR' as subbiltype,
  phritm.drug_des as mat_des,
  phritm.drug_batch as matnr,
  pharhd.zeff_date as zdate
  from zpharmacy_bill as pharhd
  inner join zphr_drug_itm as phritm
on pharhd.zpatient_id   = phritm.zpatient_id
and pharhd.zphar_bill_no = phritm.zphar_bill_no
and pharhd.adm_id        = phritm.adm_id
and pharhd.stlocation    = phritm.stlocation     ;


  return select *
   from :lt_all_subbill;

  endmethod.
ENDCLASS.
