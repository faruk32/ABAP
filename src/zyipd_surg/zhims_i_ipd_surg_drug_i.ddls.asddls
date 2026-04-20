@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Surgery Drug Batch item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_IPD_SURG_DRUG_I
  as select from zipd_surg_drug_i
  association to parent ZHIMS_I_IPD_SURG_HDR as _parent on  $projection.Patientid = _parent.Patientid
                                                        and $projection.Admid     = _parent.Admid
                                                        and $projection.Sydate    = _parent.Sydate
{
  key admid           as Admid,
  key patientid       as Patientid,
  key itemno          as Itemno,
  key sydate          as Sydate,
      material        as Material,
      drug            as Drug,
      batch           as Batch,
      expdate         as Expdate,
      stlocation,
      cuky_field      as CukyField,
      @Semantics.amount.currencyCode :'CukyField'
      rate            as Rate,
      unit_field      as UnitField,
      @Semantics.quantity.unitOfMeasure :'UnitField'
      quan            as Quan,
      uom             as Uom,
      cancel_rsn      as Cancelrsn,
      remarks         as Remarks,
      cancel          as Cancel,
      candt           as Candt,
      cancelby        as Cancelby,
      zcreatedat      as Zcreatedat,
      zchngdby        as Zchngdby,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _parent
}
