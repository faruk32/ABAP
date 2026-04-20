CLASS zcl_tf_delayed_visits DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.

    " This method signature must match the CDS Table Function
    CLASS-METHODS get_delayed_visits FOR TABLE FUNCTION ZHIMS_TF_DELAYED_VISITS.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_DELAYED_VISITS IMPLEMENTATION.


  METHOD get_delayed_visits BY DATABASE FUNCTION
                            FOR HDB
                            LANGUAGE SQLSCRIPT
                            OPTIONS READ-ONLY
                            USING zipd_doc_consult zipd_adm.

    /*Admission Header */
    lt_raw = SELECT
               it.client,
               it.patient_id,
               it.adm_id,
               it.slno,
               adm.full_name,
               it.docname,
               it.vdate,
               it.vtime,
               it.remarks,
               adm.adm_date,
               adm.adm_time,
               TO_TIMESTAMP( CONCAT( it.vdate, it.vtime ), 'YYYYMMDDHH24MISS' ) AS visit_ts,
               TO_TIMESTAMP( CONCAT( adm.adm_date, adm.adm_time ), 'YYYYMMDDHH24MISS' ) AS adm_ts
             FROM zipd_doc_consult AS it
             INNER JOIN zipd_adm AS adm
               on it.patient_id = adm.patient_id
               AND it.adm_id     = adm.adm_id
             ;


    lt_calc = SELECT
                *,
                LAG(visit_ts, 1) OVER ( PARTITION BY client, patient_id, adm_id, docname ORDER BY vdate, vtime ) AS prev_visit_ts
              FROM :lt_raw;


    RETURN SELECT
             client,
             patient_id,
             adm_id,
             slno,
             full_name,
             docname,
             vdate,
             vtime,
             remarks,

             /* Reference Type */
             CASE
               WHEN prev_visit_ts IS NULL THEN 'DELAY FROM ADMISSION'
               ELSE 'DELAY FROM PREVIOUS VISIT'
             END AS prev_ref_type,

             /* Reference Date/Time (for display) */

             CASE
               WHEN prev_visit_ts IS NULL THEN adm_date
               ELSE TO_DATS(prev_visit_ts)
             END AS prev_date,

             CASE
               WHEN prev_visit_ts IS NULL THEN adm_time

               ELSE TO_VARCHAR(prev_visit_ts, 'HH24MISS')
             END AS prev_time,

             /* Calculate Seconds Diff */
             SECONDS_BETWEEN(
                COALESCE(prev_visit_ts, adm_ts),
                visit_ts
             ) AS delay_seconds,

             /* Display HH:MM */

             CAST( CAST( FLOOR( SECONDS_BETWEEN( COALESCE(prev_visit_ts, adm_ts), visit_ts ) / 3600 ) AS INTEGER ) AS VARCHAR ) || ':' ||
             LPAD( CAST( MOD( SECONDS_BETWEEN( COALESCE(prev_visit_ts, adm_ts), visit_ts ), 3600 ) / 60 AS INTEGER ), 2, '0' )
             AS delay_display

           FROM :lt_calc
           /* Filter: 36 hours * 3600 seconds = 129600 */
           WHERE SECONDS_BETWEEN( COALESCE(prev_visit_ts, adm_ts), visit_ts ) > 129600;

  ENDMETHOD.
ENDCLASS.
