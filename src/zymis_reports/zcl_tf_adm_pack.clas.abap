CLASS zcl_tf_adm_pack DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION ytf_adm_package.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_ADM_PACK IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zipd_adm_pack_hd.

    declare lt_all_adm_pack table (

       client       nvarchar(3),
       patientId    nvarchar(10),
       admid        nvarchar( 10 ),
       packname     nvarchar( 1000 ),
       packRate     decimal(13,2),
       cuky         nvarchar( 3 )
       );

      INSERT INTO :lt_all_adm_pack
      SELECT DISTINCT
            pack.client        as client,
            pack.patient_id     as patientId,
            pack.adm_id as admid,
            string_agg( pack.admpack, ',') as packname,
            sum( pack.pack_amount ) as packRate,
            'INR' as cuky

            from zipd_adm_pack_hd as pack
            group by client, patient_Id, adm_id, cuky;

            return select
        client,
        patientid,
        admid,
        packname,
        max( packRate ) as packRate,
        cuky
        from :lt_all_adm_pack group by client, patientId, admid, packname, cuky;

  endmethod.
ENDCLASS.
