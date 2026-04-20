CLASS zcl_tf_ipd_fbill_list3 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION ztf_fbill_list_iii.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_IPD_FBILL_LIST3 IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zipd_fbill_hdr zipd_adm
                   zipd_rcpt_hd
                   zipd_rfnd.

    declare lt_all_fbill_amt table (
        client       nvarchar(3),
        patient_id    nvarchar(10),
        ipd_bill        nvarchar(10),
        adm_id      nvarchar(10),
        patientname  nvarchar(120),
        payer        nvarchar(120),
        payerCat     nvarchar(10),
        status       nvarchar(20),
        poststatus   nvarchar(10),
        GrossAmt         decimal(13,2),
        DiscAmt      decimal(13,2),
        NetAmt      decimal(13,2),
        rcptAmt     decimal(13,2),
        pharrfndamt   decimal(13,2),
        rfndamt     decimal(13,2),
        DueAmt      decimal(13,2),
        misconcheck nvarchar( 5 ),
        cukyfield   nvarchar(3)
    );

    INSERT INTO :lt_all_fbill_amt
      SELECT DISTINCT
            fbill.client        as client,
            fbill.patient_id     as patient_id,
            fbill.ipd_bill as ipd_bill,
            fbill.adm_id as adm_id,
            fbill.patname as patientname,

            ( select distinct payeruhid from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id )    as payer,
            ( select distinct payer     from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id  )    as payerCat,
           fbill.status as status,
           fbill.salesorder as poststatus,
           fbill.misconnetamt as GrossAmt ,
           null as DiscAmt ,
           fbill.misconnetamt as NetAmt,
           ( select sum( receiptamount ) from zipd_rcpt_hd where admissionno = fbill.adm_id and finalpid = fbill.patient_id
                                                                   and billtype = 'PART2' )   as rcptAmt ,
           fbill.misconrfndamt as pharrfndamt,
           ( select sum( amount ) from zipd_rfnd where adm_id = fbill.adm_id and finalpid = fbill.patient_id
                                                                    and billtype = 'PART2' ) as rfndamt  ,
           fbill.misconpayamt as DueAmt  ,
           fbill.misconcheck as misconcheck,
           fbill.cuky as cukyfield

        from zipd_fbill_hdr as fbill;



        RETURN select
        client     ,
        patient_id ,
        ipd_bill   ,
        adm_id     ,
        patientname,
        payer      ,
        payerCat   ,
        status     ,
        poststatus ,
        max( GrossAmt   ) as GrossAmt   ,
        max( DiscAmt   ) as DiscAmt    ,
        max( NetAmt   ) as NetAmt     ,
        max( rcptAmt   ) as rcptAmt    ,
        max( pharrfndamt   ) as pharrfndamt,
        max( rfndamt   ) as rfndamt    ,
        max( DueAmt   ) as DueAmt     ,
        misconcheck,
        cukyfield

       from :lt_all_fbill_amt GROUP BY client, patient_id, ipd_bill, adm_id, patientname, payer, payerCat, status, poststatus, misconcheck, cukyfield;

  endmethod.
ENDCLASS.
