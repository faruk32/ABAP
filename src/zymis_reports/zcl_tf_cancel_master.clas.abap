CLASS zcl_tf_cancel_master DEFINITION
    PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION  ztf_cancel_master.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_CANCEL_MASTER IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zopd_bill zservices zclinic_book
                         zipd_spr zipd_spr_item
                         zipd_doctor zipd_doc_item
                         zipd_surg_hdr zipd_surg_mate_i zipd_surg_role_i zipd_surg_drug_i
                         zpharmacy_bill zphr_drug_itm.
    declare lt_all_cancel table (

   client          nvarchar(3),
   cancel_date     nvarchar(8),
   cancel_time     nvarchar(8),
   bill_type       nvarchar(20),
   bill_no         nvarchar(10),
   bill_date       nvarchar(8),
   sub_bill        number( 12 ),
   bill_item       nvarchar( 20 ),
   item_desc       nvarchar( 40 ),
   item_matnr      nvarchar( 40 ),
   doctor_id       nvarchar( 40 ),
   doctor_name     nvarchar( 80 ),
   patient_id      nvarchar(10),
   gross_bill_amt  decimal( 13,2),
   cancel_amt      decimal(13,2),
   cancel_remark   nvarchar( 40 ),
   CUKY            nvarchar(3) );

 INSERT INTO :lt_all_cancel
 SELECT
 ser.client                                 as client,
 ser.canceldate                             as cancel_date,
 null                                       as cancel_time,
 'OPDSERVICE'                               as bill_type,
 ser.opd_id                                 as bill_no,
 opd.zdate                                  as bill_date,
 null                                       as sub_bill,
 ser.slno                                   as bill_item,
 ser.ser_pack                               as item_desc,
 ser.sermatnr                               as item_matnr,
 null as doctor_id,
 null as doctor_name,
 opd.patient_id                             as patient_id,
 ( select sum( charge * quanty ) from
 zservices where opd_id = ser.opd_id and
 payer = ser.payer
 and payeruhid = ser.payeruhid
 and slno = ser.slno  )                     as gross_bill_amt,
 ser.amount                                 as cancel_amt,
 ser.cancel_rsn                             as cancel_remark,
 ser.cuky_field                             as cuky

 from zservices as ser inner join zopd_bill as opd
 on  ser.opd_id = opd.opd_bill
     and ser.payer = opd.payer
     and ser.payeruhid = opd.payeruhid
where ser.cancelby  != '';

insert into :lt_all_cancel
 select
 cli.client                                 as client,
 cli.canceldate                             as cancel_date,
 null                                       as cancel_time,
 'OPDCLINIC'                                as bill_type,
 cli.opd_id                                 as bill_no,
 opd.zdate                                  as bill_date,
 null                                       as sub_bill,
 cli.slno                                   as bill_item,
 null                                       as item_desc,
 null                                       as item_matnr,
 cli.doctorid as doctor_id,
 cli.docname as doctor_name,
 opd.patient_id                             as patient_id,
 ( select sum( doctor_pymt * 1 ) from
 zclinic_book where opd_id = cli.opd_id and
 payer = cli.payer
 and payeruhid = cli.payeruhid
 and slno = cli.slno  )                     as gross_bill_amt,
 cli.amount                                 as cancel_amt,
 cli.cancel_rsn                             as cancel_remark,
 cli.cuky_field                             as cuky

 from zclinic_book as cli inner join zopd_bill as opd
 on  cli.opd_id = opd.opd_bill
     and cli.payer = opd.payer
     and cli.payeruhid = opd.payeruhid
     where cli.cancelby  != '';


insert into :lt_all_cancel
 select
 item.client                                   as client,
 item.candt                                          as cancel_date,
 null                                          as cancel_time,
 'PHARMACY'                                    as bill_type,
 item.zphar_bill_no                            as bill_no,
 phar.zdate                                    as bill_date,
 null                                          as sub_bill,
 item.itm_no                                   as bill_item,
 item.drug_des                                 as item_desc,
 item.drug_batch                               as item_matnr,
 null as doctor_id,
 null as doctor_name,
 phar.zpatient_id                              as patient_id,
 ( select sum( zrate * zqty ) from
 zphr_drug_itm where zphar_bill_no = item.zphar_bill_no and
 zpatient_id = item.zpatient_id
 and stlocation = item.stlocation
 and itm_no = item.itm_no  )                    as gross_bill_amt,
 item.znet_amt                                  as cancel_amt,
 item.cancel_rsn                                as cancel_remark,
 item.cuky_field                                as cuky

 from zphr_drug_itm as item inner join zpharmacy_bill as phar
 on  item.zphar_bill_no = phar.zphar_bill_no
     and item.zpatient_id = phar.zpatient_id
     and item.stlocation = phar.stlocation
     where item.cancel_rsn  != '';

insert into :lt_all_cancel
 select
 item.client                                   as client,
 item.candt                                    as cancel_date,
 null                                          as cancel_time,
 'IPDSERVICE'                                  as bill_type,
 item.adm_id                                   as bill_no,
 spr.zdate                                     as bill_date,
 item.sprno                                    as sub_bill,
 item.slno                                     as bill_item,
 item.sarvpackage                              as item_desc,
 item.matnr                                    as item_matnr,
 null as doctor_id,
 null as doctor_name,
 spr.patientid                                 as patient_id,
 item.amt                                      as gross_bill_amt,
 item.amt                                      as cancel_amt,
 item.cancel_rsn                               as cancel_remark,
 item.cuky_field                               as cuky

 from zipd_spr_item as item inner join zipd_spr as spr
 on  item.adm_id = spr.adm_id
     and item.patientid = spr.patientid
     and item.sprno = spr.sprno
     and item.zdate = spr.zdate
     where item.cancel_rsn != '';

insert into :lt_all_cancel
 select
 item.client                                   as client,
 item.candt                                    as cancel_date,
 null                                          as cancel_time,
 'IPDDOCTOR'                                   as bill_type,
 item.adm_id                                   as bill_no,
 item.sdate                                    as bill_date,
 null                                          as sub_bill,
 item.itemno                                   as bill_item,
 NULL                                 as item_desc,
 NULL                             as item_matnr,
 item.doc_visit_id  as doctor_id,
 item.doc_name      as doctor_name,
 doc.patient_id                                as patient_id,
 item.charge                                   as gross_bill_amt,
 item.charge                                   as cancel_amt,
 item.cancel_rsn                               as cancel_remark,
 item.cuky                                     as cuky

 from zipd_doc_item as item inner join zipd_doctor as doc
 on  item.adm_id = doc.adm_id
     and item.patient_id = doc.patient_id
     and item.vdate = doc.vdate
     where item.cancel_rsn  !=  '';

insert into :lt_all_cancel
 select
 item.client                                   as client,
 item.candt                                    as cancel_date,
 null                                          as cancel_time,
 'SURGMATE'                                    as bill_type,
 surg.admid                                    as bill_no,
 surg.sydate                                   as bill_date,
 null                                          as sub_bill,
 item.itemno                                   as bill_item,
* cast( case when item.material is not null and item.otroom is null
*                       then  item.material
*            when item.otroom is not null and item.material is null
*                       then  item.otroom
*                     else null
*               end as decimal(13,2) )          as item_desc,

             case when item.material is not null
                  then   item.material
                  else item.otroom
               end                             as item_desc,
 item.matnr                                    as item_matnr,
 null as doctor_id,
 null as doctor_name,
 surg.patientid                                as patient_id,
 item.rate                                     as gross_bill_amt,
 item.rate                                     as cancel_amt,
 item.cancel_rsn                               as cancel_remark,
 item.cuky                                     as cuky

 from zipd_surg_mate_i as item inner join zipd_surg_hdr as surg
 on  item.admid = surg.admid
     and item.patientid = surg.patientid
     and item.sydate = surg.sydate
     where item.cancel_rsn  !=  '';

insert into :lt_all_cancel
 select
 item.client                                   as client,
 item.candt                                    as cancel_date,
 null                                          as cancel_time,
 'SURGDOC'                                     as bill_type,
 surg.admid                                    as bill_no,
 surg.sydate                                   as bill_date,
 null                                          as sub_bill,
 item.itemno                                   as bill_item,
 null                                   as item_desc,
 null                                          as item_matnr,
 null as doctor_id,
 item.hosdoc as doctor_name,
 surg.patientid                                as patient_id,
 item.fees                                     as gross_bill_amt,
 item.fees                                     as cancel_amt,
 item.cancel_rsn                               as cancel_remark,
 item.cuky_field                               as cuky

 from zipd_surg_role_i as item inner join zipd_surg_hdr as surg
 on  item.admid = surg.admid
     and item.patientid = surg.patientid
     and item.sydate = surg.sydate
     where item.cancel_rsn  !=  '';


insert into :lt_all_cancel
 select
 item.client                                   as client,
 item.candt                                    as cancel_date,
 null                                          as cancel_time,
 'SURGDRUG'                                    as bill_type,
 surg.admid                                    as bill_no,
 surg.sydate                                   as bill_date,
 null                                          as sub_bill,
 item.itemno                                   as bill_item,
 item.drug                                     as item_desc,
 null as doctor_id,
 null as doctor_name,
 item.material                                 as item_matnr,
 surg.patientid                                as patient_id,
( select sum( rate * quan ) from
 zipd_surg_drug_i where admid = surg.admid
     and patientid = surg.patientid
     and sydate = surg.sydate
     and itemno = item.itemno  )               as gross_bill_amt,
 ( select sum( rate * quan ) from
 zipd_surg_drug_i where admid = surg.admid
     and patientid = surg.patientid
     and sydate = surg.sydate
     and itemno = item.itemno  )                                     as cancel_amt,
 item.cancel_rsn                               as cancel_remark,
 item.cuky_field                               as cuky

 from zipd_surg_drug_i as item inner join zipd_surg_hdr as surg
 on  item.admid = surg.admid
     and item.patientid = surg.patientid
     and item.sydate = surg.sydate
     where item.cancel_rsn  !=  '';

 return select * from :lt_all_cancel  ;



  endmethod.
ENDCLASS.
