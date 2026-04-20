CLASS zcl_tf_phar_rcpt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION  ztf_phar_rcpt
      .
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_PHAR_RCPT IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                  LANGUAGE SQLSCRIPT
                  OPTIONS  READ-ONLY
                  USING zphar_rcpt zphar_rcpt_itm zphar_rfnd.

    declare lt_all_phar table (

      client              nvarchar(3),
      zpatientid          nvarchar(10),
      patientname         nvarchar(120),
      customertype        nvarchar(20),
      billno              nvarchar(10),
      transactiondate     nvarchar(8),
      billdate            nvarchar(8),
      billamt             decimal(13,2),
      rcptno              nvarchar(10),
      rcptitm             nvarchar( 20 ),
      rcptdate            nvarchar(8),
      rcptamt             decimal(13,2),
      dueamt              decimal( 13,2),
      zpaymntmode         nvarchar(20),
      zdocno              nvarchar(15),
      receiptzchngdby     nvarchar(12),
      receiptcreatedat    decimal( 21,7),
      rfndno              nvarchar(10),
      rfnddate            nvarchar(8),
      refundamt           decimal(13,2),
      cuky                nvarchar( 3 ),
      refundzchngdby      nvarchar(12) );

*     lt_header = SELECT *
*     FROM zphar_rcpt AS rcpthd;
**     WHERE rcpthd.zdate = transactiondate;
*
*     lt_item = SELECT
*     rcptitm.zpatient_id as Zpatientid,
*     rcptitm.bill_no as billno,
*     rcptitm.rcptno as Rcptno,
*     rcptitm.item_no as Rcptitemno,
*     rcptitm.zamt as rcptamt,
*     rcptitm.zpaymnt_mode as zpaymntmode,
*     rcptitm.zdoc_no as zdocno
*     from zphar_rcpt_itm as rcptitm
*     where rcptitm.bill_no in (SELECT bill_no FROM :lt_header)
*     and rcptitm.rcptno in ( select rcptno from :lt_header );

    INSERT INTO :lt_all_phar
    SELECT
     rcpthd.client as client,
     rcpthd.zpatient_id     as zpatientid ,
     rcpthd.zpatient_name as patientname,
     rcpthd.customer_status as customertype,
     rcpthd.bill_no   as billno,
     left(to_varchar(rcptitm.zdate, 'YYYYMMDD'), 8) as transactiondate,
     left(to_varchar(rcpthd.zdate, 'YYYYMMDD'), 8) as billdate,
     null as billamt ,
     rcpthd.rcptno          as rcptno,
     rcptitm.item_no as rcptitm,
     left(to_varchar(rcptitm.zdate, 'YYYYMMDD'), 8) as rcptdate,
     rcptitm.zamt as rcptamt,
     rcpthd.total_due_amt as dueamt,
     rcptitm.zpaymnt_mode as zpaymntmode,
     rcptitm.zdoc_no as zdocno,
     rcptitm.zchngdby        as receiptzchngdby,
     rcptitm.zcreatedat as receiptcreatedat,
     null as rfndno,
     null as rfnddate ,
     null as refundamt,
     rcptitm.cuky as cuky,
     null as refundzchngdby
     from zphar_rcpt as rcpthd
     inner join  zphar_rcpt_itm as rcptitm
     on rcpthd.bill_no = rcptitm.bill_no
     and rcpthd.zpatient_id = rcptitm.zpatient_id
     and rcpthd.rcptno = rcptitm.rcptno
     where rcpthd.recpt_amt > 0 ;
*     where
*     rcpthd.zdate = transactiondate;

 insert into :lt_all_phar
    select
     rfnd.client as client,
     rfnd.uhid     as zpatientid ,
     rfnd.zpatient_name as patientname,
     rfnd.zcust_status as customertype,
     rfnd.zrfnd_bill_no   as billno,
     left(to_varchar(rfnd.ztran_date, 'YYYYMMDD'), 8) as transactiondate,
     rfnd.zdate as billdate,
     null as billamt ,
     null as rcptno,
     null as rcptitm,
     null as rcptdate,
     null as rcptamt,
     null as dueamt,
    'CASH' as zpaymntmode,
     null as zdocno,
     null as receiptzchngdby,
     null as receiptcreatedat,
     rfnd.zrefund as rfndno,
     rfnd.ztran_date as rfnddate ,
     rfnd.total_ref_amt as refundamt,
     rfnd.cuky as cuky,
     rfnd.zchngdby        as refundzchngdby
     from zphar_rfnd as rfnd
      where rfnd.total_ref_amt > 0 ;

*     where
*     rfnd.ztran_date = transactiondate;

   return select * from :lt_all_phar  ;


  endmethod.


  METHOD if_oo_adt_classrun~main.

  ENDMETHOD.
ENDCLASS.
