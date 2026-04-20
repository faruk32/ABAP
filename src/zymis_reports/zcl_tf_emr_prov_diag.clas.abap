CLASS zcl_tf_emr_prov_diag DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION ztf_emr_prov_diag.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_EMR_PROV_DIAG IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                     LANGUAGE SQLSCRIPT
                     OPTIONS  READ-ONLY
                     USING zipd_adm
                     zmax_ipd_admission.


    declare lt_all_emr_field table (

          client       nvarchar(3),
          patientId    nvarchar(10),
          admno        nvarchar(10),
          admdate         nvarchar(8),
          prodiag      nvarchar(1000),
          nextadmdate      nvarchar(8),
          emrno        nvarchar(20),
          emrdate     nvarchar(8)
          );

          INSERT INTO :lt_all_emr_field
          SELECT DISTINCT
          adm.mandt as client   ,
          adm.patient_id as patientId,
          adm.adm_id as admno    ,

          ( select distinct adm_date from zipd_adm where adm_id = maxadm.adm_id ) as admdate     ,
          null as prodiag,

          ( select distinct adm_date from zipd_adm where adm_id = maxadm.sndadmission )  as nextadmdate,

*          ( select distinct emrno from zemr_nrl_treat where patientid = adm.patient_id )
          null as emrno,
*          ( select distinct zdate from zemr_nrl_treat where patientid = adm.patient_id )
          null as  emrdate

          from zipd_adm as adm
          inner join zmax_ipd_admission as maxadm
          on adm.adm_id = maxadm.adm_id;

*          inner join zemr_nrl_treat as emr
*          on emr.patientid = adm.patient_id;
*          and zdate between date and dischrg ;

          return select * FROM :lt_all_emr_field;
*        client,
*        patientid,
*        admno,
*        admdate,
*        prodiag,
*        nextadmdate,
*        emrno,
*        emrdate
*        from :lt_all_emr_field group by client, patientId, admno, admdate, prodiag,nextadmdate, emrno, emrdate;


  endmethod.
ENDCLASS.
