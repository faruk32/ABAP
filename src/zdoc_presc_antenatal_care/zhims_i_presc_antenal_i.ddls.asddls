@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for ZPRESC_ANTENAL_I'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_PRESC_ANTENAL_I
  as select from zpresc_antenal_i
  association to parent ZHIMS_I_PRESC_ANTENAL as _anitem on  $projection.OpdBill = _anitem.OpdBill
                                                         and $projection.Zuid    = _anitem.Zuid
{
  key zuid            as Zuid,
  key opd_bill        as OpdBill,
  key itemno          as Itemno,
      predata         as predata,
      zdate           as Zdate,
      week            as Week,
      place           as Place,
      method          as Method,
      weight          as Weight,
      gernder         as Gernder,
      complication    as Complication,
      feeding         as Feeding,
      outcome         as Outcome,
      zlcllastchanged as Zlcllastchanged,
      zlastchanged    as Zlastchanged,
      _anitem
}
