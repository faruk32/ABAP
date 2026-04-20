CLASS zcl_tf_prescription DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    CLASS-METHODS: get_data FOR TABLE FUNCTION ztf_e_prescription.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_PRESCRIPTION IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                     LANGUAGE SQLSCRIPT
                     OPTIONS  READ-ONLY
                     USING zmedicine_pres zcardiology zopd_oncology zpresc_ortho
                           zopd_pulmonology zpresc_paedia zpresc_obst_gyno zgensurgery_pres
                           zopd_card_thaor zeye_pres zopd_urology zneurology_pres
                           zneurosurg_pres zpresc_nephro zent_pres zpresc_antenatal
                           zopd_endocrino zdermatology
                           zneonatology_p zdental_pres zpresc_plastic zpresc_psych.

    declare lt_e_pres table (
    client      nvarchar(3),
    patientid   nvarchar(10),
    opd_bill    nvarchar(10),
    zuuid       VARBINARY(16),
    patientname nvarchar(50),
    opddate     nvarchar(8),
    opdtime     nvarchar(20),
    doctorname  nvarchar(40),
    payername   nvarchar(100),
    department  nvarchar(50) );

 INSERT INTO :lt_e_pres
 SELECT
 pres.client                           as client,
 pres.patientid                        as patientid,
 pres.opd_bill                         as opd_bill,
 pres.zuid                             as zuuid,
 pres.patientname                      as patientname,
 pres.opddate                          as opddate,
 to_varchar(to_timestamp(pres.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 pres.doctorname                       as doctorname,
 pres.payername                        as payername,
 'GP / Internal Medicine'              as department
 from zmedicine_pres as pres;

 insert into :lt_e_pres
 select distinct
 card.client                           as client,
 card.patientid                        as patientid,
 card.opd_bill                         as opd_bill,
 card.zuuid                            as zuuid,
 card.patientname                      as patientname,
 card.zbilldate                        as opddate,
 to_varchar(to_timestamp(card.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 card.doctorname                       as doctorname,
 card.payername                        as payername,
 'Cardiology'                          as department
 from zcardiology as card;
*
 insert into :lt_e_pres
 select
 opd.client                           as client,
 opd.patientid                        as patientid,
 opd.opdbill                          as opd_bill,
 opd.zuuid                            as zuuid,
 opd.patientname                      as patientname,
 opd.opddate                          as opddate,
 opd.ztime                            as opdtime,
 opd.doctorname                       as doctorname,
 opd.payername                        as payername,
 'Surgical Oncology'                  as department
 from zopd_oncology as opd;

 insert into :lt_e_pres
 select
 ortho.client                           as client,
 ortho.patientid                        as patientid,
 ortho.opd_bill                         as opd_bill,
 ortho.zuid                             as zuuid,
 ortho.patientname                      as patientname,
 ortho.opddate                          as opddate,
 to_varchar(to_timestamp(ortho.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 ortho.doctorname                       as doctorname,
 ortho.payername                        as payername,
 'Orthopaedics'                         as department
 from zpresc_ortho as ortho;

 insert into :lt_e_pres
 select
 pul.client                           as client,
 pul.patientid                        as patientid,
 pul.opdbill                          as opd_bill,
 pul.zuuid                            as zuuid,
 pul.patientname                      as patientname,
 pul.opddate                          as opddate,
 pul.ztime                            as opdtime,
 pul.doctorname                       as doctorname,
 pul.payername                        as payername,
 'Pulmonology'                        as department
 from zopd_pulmonology as pul;

 insert into :lt_e_pres
 select
 pae.client                           as client,
 pae.patientid                        as patientid,
 pae.opd_bill                         as opd_bill,
 pae.zuid                             as zuuid,
 pae.patientname                      as patientname,
 pae.opddate                          as opddate,
 pae.ztime                            as opdtime,
 pae.doctorname                       as doctorname,
 pae.payername                        as payername,
 'Paediatrics'                        as department
 from zpresc_paedia as pae;

 insert into :lt_e_pres
 select
 gyno.client                           as client,
 gyno.patientid                        as patientid,
 gyno.opd_bill                         as opd_bill,
 gyno.zuid                             as zuuid,
 gyno.patientname                      as patientname,
 gyno.opddate                          as opddate,
 to_varchar(to_timestamp(gyno.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 gyno.doctorname                       as doctorname,
 gyno.payername                        as payername,
 'OBG-Gynaecological Record'           as department
 from zpresc_obst_gyno as gyno;

 insert into :lt_e_pres
 select
 gen.client                           as client,
 gen.patientid                        as patientid,
 gen.opd_bill                         as opd_bill,
 gen.zuid                             as zuuid,
 gen.patientname                      as patientname,
 gen.opddate                          as opddate,
 to_varchar(to_timestamp(gen.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 gen.doctorname                       as doctorname,
 gen.payername                        as payername,
 'General Surgery'                    as department
 from zgensurgery_pres as gen;

 insert into :lt_e_pres
 select
 card.client                           as client,
 card.patientid                        as patientid,
 card.opd_bill                         as opd_bill,
 card.zuuid                            as zuuid,
 card.patientname                      as patientname,
 card.visitdate                        as opddate,
 to_varchar(to_timestamp(card.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 card.doctorname                       as doctorname,
 card.payername                        as payername,
 'Cardiothoracic'                      as department
 from zopd_card_thaor as card;

 insert into :lt_e_pres
 select
 eye.client                           as client,
 eye.patientid                        as patientid,
 eye.opdbill                          as opd_bill,
 eye.zuid                             as zuuid,
 eye.patientname                      as patientname,
 eye.zdate                            as opddate,
 to_varchar(to_timestamp(eye.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 eye.doctorname                       as doctorname,
 eye.payername                        as payername,
 'Ophthalmology'                      as department
 from zeye_pres as eye;

 insert into :lt_e_pres
 select
 uro.client                           as client,
 uro.patientid                        as patientid,
 uro.opdbill                          as opd_bill,
 uro.zuuid                            as zuuid,
 uro.patientname                      as patientname,
 uro.opddate                          as opddate,
 to_varchar(to_timestamp(uro.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 uro.doctorname                       as doctorname,
 uro.payername                        as payername,
 'Urology'                            as department
 from zopd_urology as uro;

 insert into :lt_e_pres
 select
 neuro.client                           as client,
 neuro.patientid                        as patientid,
 neuro.opd_bill                         as opd_bill,
 neuro.zuid                             as zuuid,
 neuro.patientname                      as patientname,
 neuro.opddate                          as opddate,
 to_varchar(to_timestamp(neuro.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 neuro.doctorname                       as doctorname,
 neuro.payername                        as payername,
 'Neurology'                            as department
 from zneurology_pres as neuro;

 insert into :lt_e_pres
 select
 neur.client                           as client,
 neur.patientid                        as patientid,
 neur.opdbill                          as opd_bill,
 neur.zuid                             as zuuid,
 neur.patientname                      as patientname,
 neur.fdate                            as opddate,
 to_varchar(to_timestamp(neur.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 neur.doctorname                       as doctorname,
 neur.payername                        as payername,
 'Neurosurgery'                        as department
 from zneurosurg_pres as neur;

 insert into :lt_e_pres
 select
 nep.client                            as client,
 nep.patientid                         as patientid,
 nep.opd_bill                          as opd_bill,
 nep.zuid                              as zuuid,
 nep.patientname                       as patientname,
 nep.opddate                           as opddate,
 to_varchar(to_timestamp(nep.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 nep.doctorname                        as doctorname,
 nep.payername                         as payername,
 'Nephrology'                          as department
 from zpresc_nephro as nep;

 insert into :lt_e_pres
 select
 ent.client                            as client,
 ent.patientid                         as patientid,
 ent.opd_bill                          as opd_bill,
 ent.zuid                              as zuuid,
 ent.patientname                       as patientname,
 ent.opddate                           as opddate,
 to_varchar(to_timestamp(ent.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 ent.doctorname                        as doctorname,
 ent.payername                         as payername,
 'ENT'                                 as department
 from zent_pres as ent;

 insert into :lt_e_pres
 select
 anten.client                            as client,
 anten.patientid                         as patientid,
 anten.opd_bill                          as opd_bill,
 anten.zuid                              as zuuid,
 anten.patientname                       as patientname,
 anten.opddate                           as opddate,
 to_varchar(to_timestamp(anten.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 anten.doctorname                        as doctorname,
 anten.payername                         as payername,
 'OBG-Maternity Record(Antenatal)'       as department
 from zpresc_antenatal as anten;

 INSERT INTO :lt_e_pres
 SELECT
 endo.client                            as client,
 endo.patientid                         as patientid,
 endo.opd_bill                          as opd_bill,
 endo.zuuid                             as endo,
 endo.patientname                       as patientname,
 endo.zdate                             as opddate,
 CASE
    WHEN LENGTH(endo.zcreatedat) >= 14
         AND endo.zcreatedat <> '00000000000000'
    THEN TO_VARCHAR(
            TO_TIMESTAMP(SUBSTR(endo.zcreatedat, 1, 14), 'YYYYMMDDHH24MISS'),
            'HH24:MI:SS'
         )
    ELSE ''
END AS opdtime,
 endo.doctorname                        as doctorname,
 endo.payername                         as payername,
 'Endocrinology-Assessment Form Ver 3'  as department
 from zopd_endocrino as endo;

 insert into :lt_e_pres
 select
 neo.client                             as client,
 neo.patientid                          as patientid,
 neo.opd_bill                           as opd_bill,
 neo.zuid                               as zuuid,
 neo.patientname                        as patientname,
 neo.opddate                            as opddate,
 neo.ztime                              as opdtime,
 neo.doctorname                         as doctorname,
 neo.payername                          as payername,
 'Neonatology'                          as department
 from zneonatology_p as neo;

 insert into :lt_e_pres
 select
 den.client                             as client,
 den.patientid                          as patientid,
 den.opd_bill                           as opd_bill,
 den.zuid                               as zuuid,
 den.patientname                        as patientname,
 den.opddate                            as opddate,
 to_varchar(to_timestamp(den.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 den.doctorname                         as doctorname,
 den.payername                          as payername,
 'Dental'                               as department
 from zdental_pres as den;

 INSERT INTO :lt_e_pres
 SELECT
 der.client                             as client,
 der.patientid                          as patientid,
 der.opd_bill                           as opd_bill,
 der.zuuid                              as zuuid,
 der.patientname                        as patientname,
 der.zdate                              as opddate,
 CASE
    WHEN LENGTH(der.zcreatedat) >= 14
         AND der.zcreatedat <> '00000000000000'
    THEN TO_VARCHAR(
            TO_TIMESTAMP(SUBSTR(der.zcreatedat, 1, 14), 'YYYYMMDDHH24MISS'),
            'HH24:MI:SS'
         )
    ELSE ''
END AS opdtime,
 der.doctorname                         as doctorname,
 der.payername                          as payername,
 'Dermatology'                          as department
 from zdermatology as der;

 insert into :lt_e_pres
 select
 plas.client                             as client,
 plas.patientid                          as patientid,
 plas.opd_bill                           as opd_bill,
 plas.zuid                               as zuuid,
 plas.patientname                        as patientname,
 plas.opddate                            as opddate,
 to_varchar(to_timestamp(plas.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 plas.doctorname                         as doctorname,
 plas.payername                          as payername,
 'Plastic Surgery'                       as department
 from zpresc_plastic as plas;

 insert into :lt_e_pres
 select
 psych.client                             as client,
 psych.patientid                          as patientid,
 psych.opd_bill                           as opd_bill,
 psych.zuid                               as zuuid,
 psych.patientname                        as patientname,
 psych.opddate                            as opddate,
 to_varchar(to_timestamp(psych.zcreatedat, 'YYYYMMDDHH24MISS.FF7'), 'HH24:MI:SS') as opdtime,
 psych.doctorname                         as doctorname,
 psych.payername                          as payername,
 'Psychiatry'                             as department
 from zpresc_psych as psych;

return select * from :lt_e_pres  ;


  endmethod.
ENDCLASS.
