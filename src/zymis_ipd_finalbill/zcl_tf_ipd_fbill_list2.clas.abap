CLASS zcl_tf_ipd_fbill_list2 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb .
    CLASS-METHODS: get_data FOR TABLE FUNCTION ztf_fbill_list_ii.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TF_IPD_FBILL_LIST2 IMPLEMENTATION.


  METHOD get_data BY DATABASE FUNCTION FOR HDB
                   LANGUAGE SQLSCRIPT
                   OPTIONS  READ-ONLY
                   USING zipd_fbill_hdr zipd_adm
                   zipd_rcpt_hd
                   zipd_rfnd
                   zipd_adm_pack_hd.

    declare lt_all_fbill_amt table (

        client       nvarchar(3),
        patientId    nvarchar(10),
        admno        nvarchar(10),
        fbillno      nvarchar(10),
        patientname  nvarchar(120),
        packName     nvarchar(1000),
        payer        nvarchar(120),
        payerCat     nvarchar(10),
        status       nvarchar(20),
        poststatus   nvarchar(10),
        secamt       decimal(13,2),
        BedCharge    decimal(13,2),
        InvestCharge decimal(13,2),
        pharmacy     decimal(13,2),
        DocFees      decimal(13,2),
        implant      decimal(13,2),
        Opcharge     decimal(13,2),
        EquipCharge  decimal(13,2),
        OthCharge    decimal(13,2),
        PharConsum   decimal(13,2),
        Phardpco     decimal(13,2),
        AnnexAmt     decimal(13,2),
        AdmPackAmt   decimal(13,2),
        Misc         decimal(13,2),
        SerPackAmt   decimal(13,2),
        SrvChg       decimal(13,2),
        GstValue     decimal(13,2),
        PharRfnd     decimal(13,2),
        Disc         decimal(10,2),
        Beddisc    decimal(13,2),
        Investdisc decimal(13,2),
        pharmacydisc     decimal(13,2),
        DocFeesdisc      decimal(13,2),
        implantdisc      decimal(13,2),
        Opdisc     decimal(13,2),
        Equipdisc  decimal(13,2),
        Othdisc    decimal(13,2),
        PharConsumedisc   decimal(13,2),
        Miscdisc         decimal(13,2),
        grossValue   decimal(13,2),
        fbillValue   decimal(13,2),
        AfterdNetAmount decimal(13,2),
        bfadmpaidAmt      decimal(13,2),
        advpaidAmt      decimal(13,2),
        paidAmt      decimal(13,2),
        bfadmrfndAmt      decimal(13,2),
        advRfndAmt      decimal(13,2),
        RfndAmt      decimal(13,2),
        DueAmt       decimal(13,2),
        packRate     decimal(13,2),
        mischeck     nvarchar( 5 ),
        cuky         nvarchar( 3 )  ,
        Remarks      nvarchar(120)
      );

      INSERT INTO :lt_all_fbill_amt
      SELECT DISTINCT
            fbill.client        as client,
            fbill.patient_id     as patientId,
            fbill.adm_id as admno,
            fbill.ipd_bill as fbillno,
            fbill.patname as patientname,

           (  select string_agg(  admpack, ',' ) from zipd_adm_pack_hd where adm_id = fbill.adm_id and patient_id = fbill.patient_id ) as packName,

            ( select distinct payeruhid from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id )    as payer,
            ( select distinct payer     from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id  )    as payerCat,
           fbill.status as status,

           fbill.salesorder as poststatus,
*           cast( case when fbill.salesorder is not null
*                      then 'POST'
*                     else null
*                     end as nvarchar(4) ) as poststatus,

           fbill.secamt as secamt,
*
*            cast( case when fbillhead.billhead = 'BED CHARGES'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as BedCharge,
*
*            cast( case WHEN fbillhead.billhead = 'INVESTIGATIONS'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) )  as InvestCharge,
*
*            cast( case WHEN fbillhead.billhead = 'PHARMACY'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as pharmacy,
*
*            cast( case WHEN fbillhead.billhead = 'DOCTOR FEES'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as DocFees,
*
*            cast( case WHEN fbillhead.billhead = 'IMPLANTS'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as implant,
*
*            cast( case WHEN fbillhead.billhead = 'OPERATION CHARGES'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as Opcharge,
*
*            cast( case WHEN fbillhead.billhead = 'PROCEDURE CHARGES'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as EquipCharge,
*
*            cast( case WHEN fbillhead.billhead = 'OTHER CHARGES'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as OthCharge,
*
*            cast( case WHEN fbillhead.billhead = 'CONSUMABLE REFUNDS'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as PharConsum,
*
*            fbill.annex_gross_amount as AnnexAmt,
*             fbill.package_amount as AdmPackAmt,
*
*            cast( case when fbillhead.billhead = 'MISC & BEDSIDE PROCE'
*                       then  fbillhead.billamt
*                     else null
*               end as decimal(13,2) ) as Misc,

            fbill.misbedch as BedCharge,
            fbill.misinvch as InvestCharge,
            fbill.mispharch as pharmacy,
            fbill.misdocch as DocFees,
            fbill.misimpch as implant,
            fbill.misotch as Opcharge,
            fbill.misequipch as EquipCharge,
            fbill.misothch as OthCharge,
            fbill.misphconch as PharConsum,
            fbill.misphdpcch as Phardpco,
            fbill.annex_gross_amount as AnnexAmt,
            fbill.package_amount as AdmPackAmt,
            fbill.misbedsidepch as Misc,
            null as SerPackAmt,

            fbill.service_charge as SrvChg,
            fbill.misgstamt as GstValue,
*            ( select sum( amount ) from zpatbh_pharrfnd where admid = fbill.adm_id and patientid = fbill.patient_id
*                                                               and ipdbill = fbill.ipd_bill ) as PharRfnd,

*            ( select sum( total_ref_amt ) from zphar_rfnd where zpatient_id = fbill.adm_id and uhid = fbill.patient_id
*                                                               ) as PharRfnd,
            mispharrfnd as PharRfnd,
            zdisc_amt as Disc,

            fbill.misbeddis as Beddisc,
            fbill.misinvdis as Investdisc,
            fbill.misphardis as pharmacydisc,
            fbill.misdocdis as DocFeesdisc,
            fbill.misimpdis as implantdisc,
            fbill.misotdis as Opdisc,
            fbill.misequipdis as Equipdisc,
            fbill.misothdis as Othdisc,
            fbill.misphcondis as PharConsumedisc,
            fbill.misbedsidepdis as Miscdisc,

            gross_amount as grossValue,
            znet_amt as fbillValue,
            afterd_net_amount as AfterdNetAmount,

            ( select sum( receiptamount ) from zipd_rcpt_hd where admissionno = fbill.adm_id and patientid = fbill.patient_id
                                                                    ) as bfadmpaidAmt,
            ( select sum( receiptamount ) from zipd_rcpt_hd where admissionno = fbill.adm_id and advpatid = fbill.patient_id
                                                                    ) as advpaidAmt,
            ( select sum( receiptamount ) from zipd_rcpt_hd where admissionno = fbill.adm_id and finalpid = fbill.patient_id
                                                                   and billtype = 'PART1' ) as paidAmt,


            ( select sum( amount ) from zipd_rfnd where adm_id = fbill.adm_id and zpatient_id = fbill.patient_id
                                                                     ) as bfadmrfndAmt,
            ( select sum( amount ) from zipd_rfnd where adm_id = fbill.adm_id and advpatid = fbill.patient_id
                                                                     ) as advRfndAmt,
            ( select sum( amount ) from zipd_rfnd where adm_id = fbill.adm_id and finalpid = fbill.patient_id
                                                                    and billtype = 'PART1' ) as RfndAmt,
            amount as DueAmt,
            (  select sum( pack_amount ) from zipd_adm_pack_hd where adm_id = fbill.adm_id and patient_id = fbill.patient_id ) as packRate,
             mischeck as mischeck,
            fbill.cuky as cuky,
*            ( select distinct admpack  from zipd_adm_pack_hd where adm_id = fbill.adm_id and patient_id = fbill.patient_id ) as packName,
            null as Remarks

      from zipd_fbill_hdr as fbill;
*      inner join yvh_billhead_sum as fbillhead
*      on fbill.adm_id = fbillhead.admid;
*       where fbill.annex_gross_amount > 0 ;

*   INSERT INTO :lt_all_fbill_amt
*   SELECT DISTINCT
*         null   as Client,
**         to_varchar( sysuuid ) as id,
*         null     as patientId,
*         null as patientname,
*         fbillhead.admid as admno,
*         null as fbillno,
*         null as payerCat,
*         null as payer,
*         cast( case when fbillhead.billhead = 'BED CHARGES'
*                    then  fbillhead.billamt
*                  else null
*            end as decimal(13,2) ) as BedCharge,
*         cast( case when fbillhead.billhead = 'INVESTIGATIONS'
*                    then  fbillhead.billamt
*                  else null
*            end as decimal(13,2) )  as InvestCharge,
*         null as pharmacy,
*         null as DocFees,
*         null as implant,
*         null as Opcharge,
*         null as EquipCharge,
*         null as OthCharge,
*         null as PharConsum,
*         null as AnnexAmt,
*         null as AdmPackAmt,
*         null as Misc,
*         null as SerPackAmt,
*         null as SrvChg,
*         null as GstValue,
*         null as PharRfnd,
*         null as Disc,
*         null as fbillValue,
*         null as paidAmt,
*         null as RfndAmt,
*         null as DueAmt,
*         fbillhead.cukyfield as cuky,
*         null as packName,
*         null as Remarks
*
*   from yvh_billhead_sum as fbillhead;
/*             fbill.client        as client,
            fbill.patient_id     as patientId,
            fbill.patname as patientname,
            fbill.adm_id as admno,
            fbill.ipd_bill as fbillno,

            ( select distinct payeruhid from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id )    as payer,
            ( select distinct payer     from zipd_adm where adm_id = fbill.adm_id and patient_id = fbill.patient_id  )    as payerCat,
           fbill.status as status,
           */

        RETURN select
        client,
        patientid,
        admno,
        fbillno,
        patientname,
        packName ,
        payer,
        payerCat,
        status,
        poststatus,
        max( secamt ) as secamt,
        max( BedCharge ) as BedCharge,
        max( InvestCharge ) as InvestCharge,
        max( pharmacy     ) as pharmacy,
        max( DocFees      ) as DocFees,
        max( implant      ) as implant,
        max( Opcharge     ) as Opcharge,
        max( EquipCharge  ) as EquipCharge,
        max( OthCharge    ) as OthCharge,
        max( PharConsum   ) as PharConsum,
        max( Phardpco     ) as Phardpco,
        max( AnnexAmt     ) as AnnexAmt,
        max( AdmPackAmt   ) as AdmPackAmt,
        max( Misc         ) as Misc,
        max( SerPackAmt   ) as SerPackAmt,
        max( SrvChg       ) as SrvChg,
        max( GstValue     ) as GstValue,
        max( PharRfnd     ) as PharRfnd,
        max( Disc         ) as Disc,
        max( Beddisc ) as Beddisc,
        max( Investdisc ) as Investdisc,
        max( pharmacydisc     ) as pharmacydisc,
        max( DocFeesdisc      ) as DocFeesdisc,
        max( implantdisc      ) as implantdisc,
        max( Opdisc     ) as Opdisc,
        max( Equipdisc  ) as Equipdisc,
        max( Othdisc    ) as Othdisc,
        max( PharConsumedisc   ) as PharConsumedisc,
        max( Miscdisc         ) as Miscdisc,
        max( grossValue   ) as grossValue,
        max( fbillValue   ) as fbillValue,
        max( AfterdNetAmount ) as AfterdNetAmount,
        max( bfadmpaidAmt ) as bfadmpaidAmt,
        max( advpaidAmt      ) as advpaidAmt,
        max( paidAmt      ) as paidAmt,
        max( bfadmrfndAmt ) as bfadmrfndAmt,
        max( advRfndAmt      ) as advRfndAmt,
        max( RfndAmt      ) as RfndAmt,
        max( DueAmt       ) as DueAmt,
        max( packRate ) as packRate,
        mischeck,
        cuky,
        Remarks
        from :lt_all_fbill_amt GROUP BY client, patientId, admno, fbillno, patientname, packname, payer, payerCat, status, poststatus, mischeck, cuky, Remarks;
  ENDMETHOD.
ENDCLASS.
