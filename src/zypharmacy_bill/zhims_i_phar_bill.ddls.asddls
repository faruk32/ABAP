@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root view for Pharmacy Bill'
define root view entity ZHIMS_I_PHAR_BILL
  as select from zpharmacy_bill      as _phar
  //  **************************************
  //  location wise fiteration added on 14.10.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = _phar.zpatient_id
    inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user
                                                and(
                                                  (
                                                    uloc.Location         = pat_reg.zloc_detl
                                                  )
                                                  or(
                                                    uloc.Location         = ''
                                                    and pat_reg.zloc_detl = 'KOLKATA'
                                                    or pat_reg.zloc_detl  = 'SILIGURI'
                                                  )
                                                )
  //  **************************************

  composition [*] of ZHIMS_I_PHAR_drug_itm as _drugItem
  composition [*] of ZHIMS_I_IPD_PHAR_DRUG as _drugItemIPD

{
  key       _phar.zpatient_id                                                                     as ZpatientId,
  key       _phar.zphar_bill_no                                                                   as ZpharBillNo,
  key       _phar.adm_id                                                                          as AdmId,
  key       _phar.stlocation                                                                      as Stlocation,
            _phar.so,
            upper(pat_reg.zloc_detl)                                                              as location,
            _phar.med_mov_doc                                                                     as MedMovDoc,
            _phar.pat_name                                                                        as PatName,
            _phar.mobile                                                                          as mobile,
            _phar.address                                                                         as address,
            _phar.pincode                                                                         as pincode,
            _phar.payername                                                                       as Payername,
            _phar.bedid                                                                           as Bedid,
            _phar.packagedets                                                                     as Packagedets,
            _phar.zdate                                                                           as Zdate,
            _phar.zeff_date                                                                       as ZeffDate,
            _phar.zeff_time                                                                       as ZeffTime,
            _phar.zprv_bill_no                                                                    as ZprvBillNo,
            _phar.zprv_bill_desc                                                                  as ZprvBillDesc,
            _phar.zcust_status                                                                    as ZcustStatus,
            _phar.medrequired,
            //            case zcust_status
            //            when 'OPD PATIEN' then 'KLOP'
            //            when 'IPD PATIEN' then 'KLIP'
            //            when 'EXT PATIEN' then 'KLPS'
            //            when 'REG PATIEN' then 'KLPS'
            //            else
            //            ''
            //            end                                                                                   as Customer_status,
            _phar.indentno,
            _phar.indentfloor,
            _phar.indentstatus,
            _phar.indentcond,
            _phar.indentauthcheck,
            _phar.customer_status                                                                 as Customer_status,
            _phar.zipd_patient_id                                                                 as ZipdPatientId,
            _phar.zopd_patient_id                                                                 as ZopdPatientId,
            _phar.zreg_patient_id                                                                 as ZregPatientId,
            _phar.zext_cust                                                                       as ZextCust,
            _phar.zref_dr                                                                         as ZrefDr,
            _phar.zhosp_dr                                                                        as ZhospDr,
            _phar.zbill_setlmnt                                                                   as ZbillSetlmnt,
            _phar.zbased_on                                                                       as ZbasedOn,
            _phar.zmanual_bill_no                                                                 as ZmanualBillNo,
            _phar.cuky_field                                                                      as CukyField,
            _phar.zgross_amt                                                                      as ZgrossAmt,
            _phar.zdisc_amt                                                                       as ZdiscAmt,
            _phar.znet_amt                                                                        as ZnetAmt,
            _phar.zdue_amt                                                                        as zdueamt,
            _phar.zrcpt_amt                                                                       as ZrcptAmt,
            _phar.zcancel_amt,
            _phar.zreturn_amt,
            _phar.attachment,
            _phar.mimetype,
            _phar.filename,
            //            rcpt_attachment,
            //            rcpt_mtype,
            //            rcpt_filename,
            @Semantics.user.createdBy: true
            _phar.zcreatedby                                                                      as ZcreatedBy,
            @Semantics.systemDateTime.createdAt: true
            _phar.zcreatedat                                                                      as ZcreatedAt,
            @Semantics.user.lastChangedBy: true
            _phar.zchngdby                                                                        as ZchangedBy,
            //      @Semantics.user.lastChangedBy: true
            //      zchngdat        as ZchngdAt,
            @Semantics.systemDateTime.localInstanceLastChangedAt: true
            _phar.zlcllastchanged                                                                 as Zlcllastchanged,
            @Semantics.systemDateTime.lastChangedAt: true
            _phar.zlastchanged                                                                    as Zlastchanged,
            @Semantics.imageUrl: true
            'https://upload.wikimedia.org/wikipedia/commons/3/34/300-300_Logo.png?20231123110433' as img_url,

            _drugItem,
            _drugItemIPD,
            // LOGIC: If location is KLIP/SLIP, HideIPD = False (Visible). Else True (Hidden).
            cast(
              case
                when _phar.stlocation = 'KLIP' or _phar.stlocation = 'SLIP'
                then ''   // ABAP_FALSE -> Visible
                else 'X'  // ABAP_TRUE  -> Hidden
              end as abap_boolean
            )                                                                                     as HideIPD,

            // LOGIC: If location is KLOP/SLOP, HideOther = False (Visible). Else True (Hidden).
            cast(
              case
                when _phar.stlocation = 'KLOP' or _phar.stlocation = 'SLOP'
                then ''   // ABAP_FALSE -> Visible
                else 'X'  // ABAP_TRUE  -> Hidden
              end as abap_boolean
            )                                                                                     as HideOther

}
