CLASS zcl_gap_timestamp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION ztf_diff_timestamp_indent.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GAP_TIMESTAMP IMPLEMENTATION.


  METHOD get_data
BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING  zmis_phar_indent_bill.

    declare lt_all_indent table (
            client      nvarchar(3),
            patientid   nvarchar(10),
            itemno      nvarchar(20),
            slno        nvarchar(20),
            billno      nvarchar(10),
            indno       nvarchar(10),
*           QuanField   DECIMAL(5,2),
            qty1        integer,
            molecule    nvarchar(130),
            drugdes     nvarchar( 40 ),
            billqty     integer,
            indcdate    nvarchar(8),
            billcdate   nvarchar(10),
            indctime    nvarchar(8),
            billctime   nvarchar(10),
            gap_seconds integer,
            gdays       integer,
            ghours      integer,
            gmin        integer,
            gsecond     integer   );

  INSERT into :lt_all_indent
  select
  '100'          as client,
  mis.paitentid       as patientid ,
  mis.itemno          as itemno    ,
  mis.slno            as slno      ,
  mis.zpharbillno     as billno    ,
  mis.indno           as indno     ,
*  mis.QuanField       as QuanField ,
  mis.qty1            as qty1      ,
  mis.molecule        as molecule  ,
  mis.drugdes         as drugdes    ,
  mis.Zqty            as billqty ,
  mis.indcdate        as indcdate  ,
  mis.billcdate       as billcdate ,
  mis.indctime        as indctime  ,
  mis.billctime       as billctime ,
  cast( case when seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          ) is null
                       then  0
             WHEN seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          ) > 864000
                       then 864000
                     ELSE seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          )
               END as integer )  as gap_seconds,
*null as gap_seconds,

  floor( seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          ) / 86400 ) as gdays,           -- 1 day = 86400 sec

  mod( floor( seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          ) / 3600 ), 24 ) as ghours, -- hours left after days

  mod( floor( seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          ) / 60 ), 60 ) as gmin, -- minutes left after hours

  mod( seconds_between(
                                             cast(concat(mis.indcdate, mis.indctime) as timestamp),
                                             cast(concat(mis.billcdate, mis.billctime) as timestamp)
                                          ), 60 ) as gsecond               -- seconds left after minutes
                                                                                                       from  zmis_phar_indent_bill as mis;
*  on  itm.indno = mis.indno
*  and  itm.paitentid = mis.paitentid
*  and itm.indno = mis.indno
*  and itm.admid = mis.admid
*  and itm.itemno = mis.itemno;

                                                                                                       RETURN select * from :lt_all_indent ;

  ENDMETHOD.
ENDCLASS.
