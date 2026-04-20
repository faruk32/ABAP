CLASS zcl_tf_opd_rcpt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION  ztf_opd_rcpt.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_OPD_RCPT IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zopd_bill zopd_rcpt_bill.

    declare lt_all_phar table (

      client              nvarchar(3),
      zpatientid          nvarchar(10),
      patientname         nvarchar(120),
      billtype            nvarchar(20),
      billno              nvarchar(10),
      transactiondate     nvarchar(8),
      billdate            nvarchar(8),
      billamt             decimal(13,2),
      cancelamt           decimal( 13,2 ),
      rcptno              nvarchar(10),
      rcptitm             nvarchar( 20 ),
      rcptdate            nvarchar(8),
      rcptdatetime        decimal( 21,7),
      rcptamt             decimal(13,2),
      dueamt              decimal( 13,2),
      zpaymntmode         nvarchar(20),
      zdocno              nvarchar(15),
      receiptzchngdby     nvarchar(12),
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
     rcpthd.patient_id     as zpatientid ,
     rcpthd.pat_name as patientname,
     rcpthd.either as billtype,
     rcpthd.opd_bill   as billno,
     left(to_varchar(rcptitm.opddate, 'YYYYMMDD'), 8) as transactiondate,
     left(to_varchar(rcpthd.zdate, 'YYYYMMDD'), 8) as billdate,
     rcpthd.net_amount as billamt ,
     rcpthd.cancel_amount as cancelamt,
     rcptitm.opd_bill as rcptno,
     rcptitm.slno as rcptitm,
     left(to_varchar(rcptitm.opddate, 'YYYYMMDD'), 8) as rcptdate,
     rcptitm.zcreatedat as rcptdatetime,
     rcptitm.opdamount as rcptamt,
     rcpthd.due_amount as dueamt,
     rcptitm.paymentmode as zpaymntmode,
     rcptitm.documentsno as zdocno,
      rcptitm.zchngdby        as receiptzchngdby,
     null as rfndno,
     null as rfnddate ,
     null as refundamt,
     rcptitm.cuky as cuky,
     rcptitm.zcreatedby  as refundzchngdby
     from zopd_bill as rcpthd
     inner join  zopd_rcpt_bill as rcptitm
     on rcpthd.opd_bill = rcptitm.opd_bill
     and rcpthd.payer = rcptitm.payer
     and rcpthd.payeruhid = rcptitm.payeruhid
     where rcpthd.rcpt_amount > 0 ;
*     where
*     rcpthd.zdate = transactiondate;

 insert into :lt_all_phar
    select
     rfnd.client as client,
     rfnd.patient_id     as zpatientid ,
     rfnd.pat_name as patientname,
     rfnd.either as billtype,
     rfnd.opd_bill   as billno,
     left(to_varchar(rfnd.refunddate, 'YYYYMMDD'), 8) as transactiondate,
     rfnd.zdate as billdate,
     rfnd.net_amount as billamt ,
     rfnd.cancel_amount as cancelamount,
     null as rcptno,
     null as rcptitm,
     null as rcptdate,
     null as rcptdatetime,
     null as rcptamt,
     null as dueamt,
    'CASH' as zpaymntmode,
     null as zdocno,
     null as receiptzchngdby,
     rfnd.opd_bill as rfndno,
     rfnd.refunddate as rfnddate ,
     rfnd.refund_amount as refundamt,
     rfnd.cuky_field as cuky,
     null       as refundzchngdby
     from zopd_bill as rfnd
      where rfnd.refund_amount > 0 ;

*     where
*     rfnd.ztran_date = transactiondate;

   return select * from :lt_all_phar  ;


  endmethod.
ENDCLASS.
