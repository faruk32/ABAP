CLASS zcl_bed_status DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS get_data
        FOR TABLE FUNCTION ztf_bed_status_api .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BED_STATUS IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT  OPTIONS  READ-ONLY
                   USING zbed_master_dtld
*                   zhims_a_bed_api
*                   zhims_d_bed_status
                   zhims_last_patient_bed_api

                   zhims_patient_details
                   zipd_discharge.
*                   zipd_disward.
*                   zipd_fbill_hdr.

    declare lt_bed_details table (
    client      nvarchar(3),
    bedid       nvarchar(10),
    bed_type    nvarchar(30),
    location    nvarchar(20),
    floor       nvarchar(20),
    ward_no     nvarchar(10),
    availability nvarchar(40),
    patientid   nvarchar(10),
    reg_id      nvarchar(10),
    name        nvarchar(120),
    age         nvarchar(10),
    gender      nvarchar(10),
    under_doc   nvarchar(40)
    );

    INSERT into:lt_bed_details
    select
            '100' as client,
            bedid,
            bed_type,
            location,
            floor,
            ward_no,
*            availability,
            case
*            when _bed.availability = 'OCCUPIED' and occ.patient_id is null
*            then 'AVAILABLE'
            when _bed.availability = 'OCCUPIED' and occ.patient_id is not null and

            exists ( select zdischargeid from zipd_discharge where zpatientid = occ.patient_id
            and zadmissionid = occ.adm_id )
*            and not exists ( SELECT diswardid FROM zipd_disward WHERE patientid = occ.patient_id
*            and admissionid = occ.adm_id )

*            and not exists ( SELECT * FROM zipd_fbill_hdr WHERE patient_id = occ.patient_id
*            and adm_id = occ.adm_id
*            and status = 'FINAL' )
            then
            'DISCHARGE INITIATED'
*            """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*            when _bed.availability = 'OCCUPIED' and occ.patient_id is null
*            and not exists ( SELECT diswardid FROM zipd_disward WHERE patientid = occ.patient_id
*            and admissionid = occ.adm_id )

*            and not exists ( SELECT * FROM zipd_fbill_hdr WHERE patient_id = occ.patient_id
*            and adm_id = occ.adm_id
*            and status = 'FINAL' )
*            then
*            'WRONG DATA'
*            """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
            else _bed.availability
            end as availability,

            case
            when _bed.availability = 'OCCUPIED'
            THEN occ.patient_id
            else  null
            end as patientid,
            case
            when _bed.availability = 'OCCUPIED'
            THEN reg.zpatient_id
            else null
            end as reg_id,
*
            case
            when _bed.availability = 'OCCUPIED'
            THEN reg.concatenated_name
            else null
            end as name,
*
            case
            when _bed.availability = 'OCCUPIED'
            THEN reg.zage
            else null
            end as age,
*
            case
            when _bed.availability = 'OCCUPIED'
            THEN reg.zgender
            else null
            end as gender,
            case
            when _bed.availability = 'OCCUPIED'
            THEN occ.adm_under
            else null
            end as under_doc

            from zbed_master_dtld as _bed
*            left outer join zhims_last_patient_bed_api as occ
            left outer join
            (
            select *
            from (
              select
                  patient_id,
                  adm_id,
                  currentbed1,
                  adm_under,
                  FormDate,
                  ToDate,
                  Efftime,
                  row_number() over (
                      partition by currentbed1
                      order by ToDate desc, Efftime desc
                  ) as rn from
              zhims_last_patient_bed_api
            )
            where rn = 1
            )
            as occ
            on _bed.bedid = occ.currentbed1
*            on occ.currentbed1 = _bed.bedid
            and occ.patient_id <> ''

            left outer join zhims_patient_details as reg
            on occ.patient_id = reg.customerid
            and occ.patient_id <> ''
            where _bed.dummystatus = ''


        ;

        RETURN
        select
        client          as client,
        bedid           as bedid,
        bed_type        as bedtype,
        location        as location,
        floor           as floor,
        ward_no         as wardno,
        availability    as status,
        patientid       as patientid,
        reg_id          as reg_id,
        name            as name,
        age             as age ,
        gender          as gender,
        under_doc       as under_doc

        from :lt_bed_details ;


  ENDMETHOD.
ENDCLASS.
