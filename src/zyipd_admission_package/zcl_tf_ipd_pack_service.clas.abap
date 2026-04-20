CLASS zcl_tf_ipd_pack_service DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION  zp_tf_ipd_pack_service.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_IPD_PACK_SERVICE IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                LANGUAGE SQLSCRIPT
                OPTIONS  READ-ONLY
                USING  zipd_adm zfinalbillhead
                 zipd_spr_item zipd_doc_item
                 zipd_bed_item
                zipd_surg_role_i
                zipd_surg_mate_i
                zphr_drug_itm
                zpharmacy_bill.
*                zipd_surg_pro_i  zipd_surg_drug_i.
*                  .
    declare lt_all_service table (
     client              nvarchar(3),
     id                  raw(16),
     patientid           nvarchar(10),
*     ipdbill             nvarchar(10),
     currentdate         nvarchar(8),
     matnr               nvarchar(18),
     admid               nvarchar( 10 ),
*     admissiondate       nvarchar(8),
     matdesc             nvarchar(50),
     matgrp              nvarchar(20),
     billhead            nvarchar(20),
     subbillhead         nvarchar(20),
     payercat            nvarchar(10),
     payeruhid           nvarchar(10),
     payername           nvarchar(250),
     qty                 decimal(6),
     cukyfield           nvarchar(3),
     amount              decimal(13,2)
     );

  INSERT INTO :lt_all_service
  SELECT DISTINCT
         bed.client        as Client,
         to_varchar( sysuuid ) as id,
         bed.patient_id     as Patientid,
*         select distinct count( * ) as Currentdate from zipd_bed_item where 'YYYYMMDD'
*         between fromdt and todt,
         left(to_varchar(bed.fromdt, 'YYYYMMDD'), 8) as Currentdate,
         bed.presentbedid         as Matnr,
         bed.adm_id         as Admid,
         bed.presentbed       as Matdesc,
         ''        as Matgrp,
         'BED CHARGES'      as Billhead,
         'BED CHARGES'   as Subbillhead,
         ( select distinct payer from zipd_adm where adm_id = bed.adm_id and patient_id = bed.patient_id )     as Payercat,
         ( select distinct payerid from zipd_adm where adm_id = bed.adm_id and patient_id = bed.patient_id )   as Payeruhid,
         ( select distinct payeruhid from zipd_adm where adm_id = bed.adm_id and patient_id = bed.patient_id ) as Payername,
         cast(bed.noofdays as decimal(6)) as qty,
         'INR'             as cukyfield,
         bed.rate        as Amount
         from zipd_bed_item as bed
         where bed.rate > 0
         and sl_no <> 3301 ;
*        DOCTOR FEES
  insert into :lt_all_service
  select distinct
         doc.client        as Client,
         to_varchar( sysuuid ) as id,
         doc.patient_id     as Patientid,
         left(to_varchar(doc.sdate, 'YYYYMMDD'), 8) as Currentdate,
         doc.doc_visit_id         as Matnr,
         doc.adm_id         as Admid,
         doc.doc_name       as Matdesc,
         ''        as Matgrp,
         'DOCTOR FEES'      as Billhead,
         'DOCTOR FEES'      as Subbillhead,
         ( select distinct payer     from zipd_adm where adm_id = doc.adm_id and patient_id = doc.patient_id  )    as Payercat,
         ( select distinct payerid   from zipd_adm where adm_id = doc.adm_id and patient_id = doc.patient_id )    as Payeruhid,
         ( select distinct payeruhid from zipd_adm where adm_id = doc.adm_id and patient_id = doc.patient_id )    as Payername,
         cast( '1' as decimal(6)) as qty,
         'INR'             as cukyfield,
         doc.charge          as Amount
         from zipd_doc_item as doc
         where doc.charge > 0
         and doc.cancle <> 'CANCEL';
*  SERVICE
  insert into :lt_all_service
  select distinct
         spr.client        as Client,
         to_varchar( sysuuid ) as id,
         spr.patientid     as Patientid,
         left(to_varchar(spr.zdate, 'YYYYMMDD'), 8) as Currentdate,
         spr.matnr         as Matnr,
         spr.adm_id         as Admid,
         spr.sarvpackage       as Matdesc,
         spr.matgrp        as Matgrp,
*         ( select distinct billhead from zfinalbillhead where mtart = spr.matgrp and billhead = 'INVESTIGATIONS') as Billhead,
*         ( select distinct subbillhead from zfinalbillhead where mtart = spr.matgrp and billhead = 'INVESTIGATIONS') as Subbillhead,
*         'INVESTIGATIONS' as Billhead,
*         'INVESTIGATIONS' as Subbillhead,

         cast( case
*         when fbillhead.mtart = 'ZIMPLANT'
*                       then  'IMPLANTS'
                     when fbillhead.mtart = 'ZOTHERS'
                       then  fbillhead.billhead
                       when fbillhead.mtart = 'ZEQU_PROC'
                       then  fbillhead.billhead
*                     else 'INVESTIGATIONS'
                     else fbillhead.billhead
               end as nvarchar(20) ) as Billhead,

         cast( case
*         when fbillhead.mtart = 'ZIMPLANT'
*                       then  'IMPLANTS'
                     when fbillhead.mtart = 'ZOTHERS'
                       then  fbillhead.subbillhead
                       when fbillhead.mtart = 'ZEQU_PROC'
                       then  fbillhead.subbillhead
*                     else 'INVESTIGATIONS'
                     else fbillhead.subbillhead
               end as nvarchar(20) ) as Subbillhead,

         spr.payer      as Payercat,
         spr.payeruhid     as Payeruhid,
         spr.payerdes     as Payername,
         cast( spr.zqty as decimal(6)) as qty,
         'INR'             as cukyfield,
         spr.amt          as Amount
         from zipd_spr_item as spr
         inner join zfinalbillhead as fbillhead
         on mtart = spr.matgrp
         and Billhead <> 'OPERATION CHARGES' ;
*         where spr.amt > 0 ;
*  OT SURGERY
*
  insert into :lt_all_service
  select distinct
         ot_role.client        as Client,
         to_varchar( sysuuid ) as id,
         ot_role.patientid     as Patientid,
         left(to_varchar(ot_role.sydate, 'YYYYMMDD'), 8) as Currentdate,
         ot_role.rolepl         as Matnr,
         ot_role.admid         as Admid,
         ot_role.hosdoc       as Matdesc,
         ''        as Matgrp,
         'OPERATION CHARGES'      as Billhead,
         case
         when ot_role.rolepl = 'SURGEON'
         then 'SURGEON FEES'
         WHEN ot_role.rolepl = 'ANESTHETIST'
         then 'ANAESTHESIST FEES'
         WHEN ot_role.rolepl = 'ASSISTANT'
         then 'ASSISTANT FEES'
         ELSE 'OTHER SPECIALIST FEE'

         END as Subbillhead,
         ( SELECT DISTINCT payer     FROM zipd_adm WHERE adm_id = ot_role.admid and patient_id = ot_role.patientid )    as Payercat,
         ( select distinct payerid   from zipd_adm where adm_id = ot_role.admid and patient_id = ot_role.patientid )    as Payeruhid,
         ( select distinct payeruhid from zipd_adm where adm_id = ot_role.admid and patient_id = ot_role.patientid )    as Payername,
         cast( '1' as decimal(6)) as qty,
         'INR'            as cukyfield,
         ot_role.fees        as Amount
         from zipd_surg_role_i   as ot_role
         where ot_role.fees > 0
         and ot_role.cancel <> 'CANCEL';

*         OT Surgery Material
  insert into :lt_all_service
  select distinct
         ot_mate.client        as Client,
         to_varchar( sysuuid ) as id,
         ot_mate.patientid     as Patientid,
         left(to_varchar(ot_mate.sydate, 'YYYYMMDD'), 8) as Currentdate,
         ot_mate.matnr         as Matnr,
         ot_mate.admid         as Admid,
         case
         when ot_mate.otroom <> ''
         then ot_mate.otroom
         else ot_mate.material
         end       as Matdesc,
         ot_mate.matgrp        as Matgrp,
         'OPERATION CHARGES'      as Billhead,
         ( select distinct subbillhead from zfinalbillhead where mtart = ot_mate.matgrp and billhead = 'OPERATION CHARGES')  as SubBillhead,
*         ( select distinct billhead from zfinalbillhead where mtart = ot_mate.matgrp ) as Billhead,
*         ( select distinct subbillhead from zfinalbillhead where mtart = ot_mate.matgrp ) as Subbillhead,

         ( select distinct payer     from zipd_adm where adm_id = ot_mate.admid and patient_id = ot_mate.patientid )    as Payercat,
         ( select distinct payerid   from zipd_adm where adm_id = ot_mate.admid and patient_id = ot_mate.patientid )    as Payeruhid,
         ( select distinct payeruhid from zipd_adm where adm_id = ot_mate.admid and patient_id = ot_mate.patientid )    as Payername,
         cast( '1' as decimal(6)) as qty,
         'INR'            as cukyfield,
         ot_mate.rate        as Amount
         from zipd_surg_mate_i   as ot_mate
         where ot_mate.rate > 0
         and ot_mate.cancel <> 'CANCEL';
*         Pharmacy
  insert into :lt_all_service
  select distinct
         phar.client        as Client,
         to_varchar( sysuuid ) as id,
         phar.zpatient_id     as Patientid,
         left(to_varchar(phar_hdr.zeff_date, 'YYYYMMDD'), 8) as Currentdate,
         phar.drug_batch         as Matnr,
         phar_hdr.zipd_patient_id         as Admid,
*         case
*         when ot_mate.otroom <> ''
*         then ot_mate.otroom
*         else ot_mate.material
*         end       as Matdesc,
         phar.drug_des as Matdesc,
         ''        as Matgrp,
         'PHARMACY'      as Billhead,
         'PHARMACY'  as SubBillhead,

         ( select distinct payer     from zipd_adm where adm_id = phar_hdr.zipd_patient_id and patient_id = phar.zpatient_id )    as Payercat,
         ( select distinct payerid   from zipd_adm where adm_id = phar_hdr.zipd_patient_id and patient_id = phar.zpatient_id  )    as Payeruhid,
         ( select distinct payeruhid from zipd_adm where adm_id = phar_hdr.zipd_patient_id and patient_id = phar.zpatient_id )    as Payername,
         phar.zqty as qty,
         'INR'            as cukyfield,
         phar.znet_amt        as Amount
         from zphr_drug_itm   as phar inner join zpharmacy_bill as phar_hdr
         on phar.zpatient_id = phar_hdr.zpatient_id
         and phar.zphar_bill_no = phar_hdr.zphar_bill_no
         where phar.zrate > 0
         and phar.cancel <> 'CANCEL';

**         OT Surgery Drug
*  insert into :lt_all_service
*  select
*         ot_drug.client        as Client,
*         to_varchar( sysuuid ) as id,
*         ot_drug.patientid     as Patientid,
**         ot_role.ipdbill       as IpdBill,
**         doc.currentdate   as Currentdate,
**         cast(doc.currentdate as date) as Currentdate,
*         left(to_varchar(ot_drug.sydate, 'YYYYMMDD'), 8) as Currentdate,
*         ot_drug.matnr         as Matnr,
*         ot_drug.admid         as Admid,
**         doc.admissiondate as AdmissionDate,
**         cast(doc.admissiondate as date)  AdmissionDate,
**         left(to_varchar(ot.admissiondate, 'YYYYMMDD'), 8) as Admissiondate,
*         case
*         when ot_mate.otroom <> ''
*         then ot_mate.otroom
*         else ot_mate.material
*         end       as Matdesc,
*         ot_mate.matgrp        as Matgrp,
*         'OPERATION CHARGES'      as Billhead,
*         ( select subbillhead from zfinalbillhead where mtart = ot_mate.matgrp )  as SubBillhead,
*
*         ( SELECT payer     FROM zipd_adm WHERE adm_id = ot_mate.admid and patient_id = ot_mate.patientid )    as Payercat,
*         ( select payerid   from zipd_adm where adm_id = ot_mate.admid and patient_id = ot_mate.patientid )    as Payeruhid,
*         ( select payeruhid from zipd_adm where adm_id = ot_mate.admid and patient_id = ot_mate.patientid )    as Payername,
*         cast( '1' as decimal(6)) as qty,
*         'INR'            as cukyfield,
*         ot_mate.rate        as Amount
*         from zipd_surg_mate_i   as ot_mate
*         where ot_mate.rate > 0;
*         RANKING the entries for uniqueness
rank_table =
select      client,
     id              ,
     patientid       ,
     currentdate ,
     matnr   ,
     admid    ,
*     admissiondate
     matdesc   ,
     matgrp     ,
     billhead    ,
     subbillhead  ,
     payercat      ,
     payeruhid      ,
     payername       ,
     qty             ,
     cukyfield       ,
     amount    ,
     rank ( ) over ( partition by client, id
                                 order by currentdate desc ) as rank
                                 from  :lt_all_service  ;

  return select
   client,
     id              ,
     patientid       ,
     currentdate  ,
     matnr   ,
     admid    ,

     matdesc   ,
     matgrp     ,
     billhead    ,
     subbillhead  ,
     payercat      ,
     payeruhid      ,
     payername       ,
     qty             ,
     cukyfield       ,
     amount
   from :rank_table where rank = 1 and admid is not null  ;
  endmethod.
ENDCLASS.
