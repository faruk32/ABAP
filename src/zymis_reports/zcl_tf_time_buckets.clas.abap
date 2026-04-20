CLASS zcl_tf_time_buckets DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION zvt_time_buckets.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_TIME_BUCKETS IMPLEMENTATION.


  METHOD get_data
   BY DATABASE FUNCTION FOR HDB
    LANGUAGE SQLSCRIPT
    OPTIONS READ-ONLY. -- here dummy is valid inside SQLScript

    RETURN
    ( select '100' as client,  0       as low_sec, 14400       as high_sec,   '0-4 Hours'    as label FROM dummy )
    UNION all
    ( SELECT 100 AS client, 14400   AS low_sec, 28800       as high_sec,   '4-8 Hours'    as label FROM dummy )
    UNION ALL
    ( SELECT '100' AS client, 28800   AS low_sec, 43200       as high_sec,   '8-12 Hours'   as label FROM dummy )
    UNION ALL
    ( SELECT  '100' AS client, 43200   AS low_sec, 57600       as high_sec,   '12-16 Hours'  as label FROM dummy )
    UNION ALL
    ( SELECT '100' AS client, 57600   AS low_sec, 72000       as high_sec,   '16-20 Hours'  as label FROM dummy )
    UNION ALL
    ( SELECT '100' AS client, 72000   AS low_sec, 86400       as high_sec,   '20-24 Hours'  as label FROM dummy )
    UNION ALL
    ( SELECT '100' AS client, 86400   AS low_sec, 999999999   as high_sec,   '24+ Hours'    as label FROM dummy );

  ENDMETHOD.
ENDCLASS.
