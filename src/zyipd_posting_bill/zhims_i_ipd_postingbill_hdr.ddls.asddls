@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for IPD Posting bill- header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_POSTINGBILL_HDR
  as select from zipd_postingbill
  composition [0..*] of ZHIMS_I_PO_BH_BED            as _BED
  composition [0..*] of ZHIMS_I_IPD_POSTINGBILL_HEAD as _BILL_HEAD
  composition [0..*] of ZHIMS_I_PO_BH_SPR            as _SPR
  composition [0..*] of ZHIMS_I_PO_BH_DOC            as _DOC
  composition [0..*] of ZHIMS_I_PO_BH_ot             as _OT
  composition [0..*] of zhims_i_po_bh_pharma         as _PHARMA
  composition [0..*] of ZHIMS_I_PO_BH_PHARRFND       as _PHARRFND
  composition [0..*] of ZHIMS_I_PO_EXCLUDE           as _EXCLUDE

{
  key patient_id           as PatientId,
  key ipd_bill             as IpdBill,
      either               as Either,
      adm_id               as AdmId,
      patname              as Patname,
      zdate                as Zdate,
      ztime                as Ztime,
      salesorder           as Salesorder,
      @Semantics.amount.currencyCode: 'Cuky'
      gross_amount         as GrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      befr_gross_amount    as BefrGrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      package_amount       as PackageAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      excess_amount        as ExcessAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      service_charge       as ServiceCharge,
      disc_per             as DiscPer,
      @Semantics.amount.currencyCode: 'Cuky'
      zdisc_amt            as ZdiscAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      znet_amt             as ZnetAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      amount               as Amount,
      @Semantics.amount.currencyCode: 'Cuky'
      afterd_net_amount    as AfterdNetAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_gross_amount   as AnnexGrossAmount,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_service_charge as AnnexServiceCharge,
      @Semantics.amount.currencyCode: 'Cuky'
      annex_znet_amt       as AnnexZnetAmt,
      inadd_items          as InaddItems,
      @Semantics.amount.currencyCode: 'Cuky'
      non_sec_amt          as NonSecAmt,
      @Semantics.amount.currencyCode: 'Cuky'
      co_payment_amt       as CoPaymentAmt,
      approved             as Approved,
      gstin_no             as GstinNo,
      cuky                 as Cuky,
      attachment,
      mimetype,
      filename,
      @Semantics.user.createdBy: true
      zcreatedby           as Zcreatedby,
      @Semantics.user.lastChangedBy: true
      zchngdby             as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged      as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged         as Zlastchanged,
      _BED,
      _BILL_HEAD,
      _SPR,
      _DOC,
      _OT,
      _PHARMA,
      _PHARRFND,
      _EXCLUDE
}
