@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View: IPD FBill: Bed Occu Dtls Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_ZIPD_FBILL_BED_I
  as projection on ZHIMS_I_ZIPD_FBILL_BED_I
{
  key PatientId,
  key IpdBill,
  key ItmNo,
//      @UI.hidden: true
      IpdPack,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_BEDASSIGN', element: 'BedType' }}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      BedAssigned,
      @UI.hidden: true
      BedCharged,
      FromDt,
      ToDt,

      @UI.hidden: true
      @Semantics.quantity.unitOfMeasure: 'Quan'
      Quanty,
      @Semantics.amount.currencyCode: 'Cuky'
      Charge,
      @Semantics.amount.currencyCode: 'Cuky'
      Amount,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency' }}]
      Cuky,
      Quan,
      Zcreatedby,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _FBILL_HDR : redirected to parent ZHIMS_C_ZIPD_FBILL_HDR
}
