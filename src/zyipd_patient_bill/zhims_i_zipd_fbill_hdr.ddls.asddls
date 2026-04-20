@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View: IPD Final Bill'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZIPD_FBILL_HDR
  as select from zipd_fbill_hdr      as patientbill
  //  ************************************** 
  //  location wise fiteration added on 19.09.2025
  //  **************************************
    inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = patientbill.patient_id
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
  composition [0..*] of ZHIMS_I_Pat_BH_BED      as _BED
  composition [0..*] of ZHIMS_I_ZBILL_HEAD_ITEM as _ZBILL_HEAD
  composition [0..*] of ZHIMS_I_PAT_BH_SPR      as _SPR
  composition [0..*] of ZHIMS_I_PAT_BH_DOC      as _DOC
  composition [0..*] of ZHIMS_I_PAT_BH_OT       as _OT
  composition [0..*] of zhims_i_pat_bh_pharma   as _PHARMA
  composition [0..*] of ZHIMS_I_PAT_BH_PHARRFND as _PHARRFND
  composition [0..*] of ZHIMS_I_PAT_BH_EXCLUDE  as _EXCLUDE
{
  key patientbill.patient_id           as PatientId,
  key patientbill.ipd_bill             as IpdBill,
      patientbill.either               as Either,
      patientbill.adm_id               as AdmId,
      patientbill.patname              as Patname,
      patientbill.zdate                as Zdate,
      patientbill.zmdate               as Zmdate,
      patientbill.ztime                as Ztime,
      patientbill.status               as Status,
      patientbill.tparefno             as Tparefno,
      patientbill.statcount            as Statuscount,
      patientbill.salesorder           as Salesorder,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.secamt               as Secamt,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.inslimit             as Inslimit,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.gross_amount         as GrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.befr_gross_amount    as BefrGrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.package_amount       as PackageAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.excess_amount        as ExcessAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.service_charge       as ServiceCharge,
      patientbill.disc_per             as DiscPer,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.zdisc_amt            as ZdiscAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.znet_amt             as ZnetAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.amount               as Amount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.afterd_net_amount    as AfterdNetAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.annex_gross_amount   as AnnexGrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.annex_service_charge as AnnexServiceCharge,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.annex_znet_amt       as AnnexZnetAmt,
      patientbill.inadd_items          as InaddItems,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.non_sec_amt          as NonSecAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.co_payment_amt       as CoPaymentAmt,
      patientbill.approved             as Approved,
      patientbill.gstin_no             as GstinNo,
      patientbill.cuky                 as Cuky,
      patientbill.proattachment,
      patientbill.profilename,
      patientbill.promimetype,
      patientbill.finalattachment,
      patientbill.finalfilename,
      patientbill.finalmimetype,
      patientbill.part2attachment,
      patientbill.part2filename,
      patientbill.part2mimetype,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misbedch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misinvch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.mispharch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misdocch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misequipch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misothch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misotch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misphconch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misphdpcch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misimpch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misbedsidepch,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.mispharrfnd,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misbeddis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misinvdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misphardis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misdocdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misequipdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misothdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misotdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misphcondis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misimpdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misbedsidepdis,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misgstamt,
      patientbill.mischeck,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misconnetamt,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misconrfndamt,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misconpayamt,
      patientbill.misconcheck,
      patientbill.disward_flag,
      @Semantics.amount.currencyCode: 'Cuky'
      patientbill.misprodue,
      @Semantics.user.createdBy: true
      patientbill.zcreatedby           as Zcreatedby,
      @Semantics.user.lastChangedBy: true
      patientbill.zchngdby             as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      patientbill.zlcllastchanged      as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      patientbill.zlastchanged         as Zlastchanged,
      //    _association_name // Make association public
      _BED,
      _ZBILL_HEAD,
      _SPR,
      _DOC,
      _OT,
      _PHARMA,
      _PHARRFND,
      _EXCLUDE
}
