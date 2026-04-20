@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basis view for IPD Posting bill Bed- item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_POSTINGBILL_BED
  as select from zipd_pobill_bed
  association to parent ZHIMS_I_IPD_POSTINGBILL_HDR as _FBILL_HDR on  $projection.PatientId = _FBILL_HDR.PatientId
                                                                  and $projection.IpdBill   = _FBILL_HDR.IpdBill
{
      // No need to use this CDS anymore *** RAJIB *** 21-01-2025
  key patient_id      as PatientId,
  key ipd_bill        as IpdBill,
  key itm_no          as ItmNo,
      ipd_pack        as IpdPack,
      bed_assigned    as BedAssigned,
      bed_charged     as BedCharged,
      from_dt         as FromDt,
      to_dt           as ToDt,
      @Semantics.quantity.unitOfMeasure: 'quan'
      quanty          as Quanty,
      @Semantics.amount.currencyCode: 'Cuky'
      charge          as Charge,
      @Semantics.amount.currencyCode: 'Cuky'
      amount          as Amount,
      cuky            as Cuky,
      quan            as Quan,
      @Semantics.user.createdBy: true
      zcreatedby      as Zcreatedby,
      @Semantics.user.lastChangedBy: true
      zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged    as Zlastchanged,
      _FBILL_HDR
}
