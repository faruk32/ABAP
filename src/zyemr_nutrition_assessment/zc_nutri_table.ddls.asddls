@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Nutrition Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZC_NUTRI_TABLE
  as projection on ZI_NUTRI_TABLE
{
      @EndUserText.label:'Inp No.'
  key patient_code,
      @EndUserText.label:'Entry Date'
  key entry_date,
      @EndUserText.label:'Entry Time'
  key entry_time,
      @EndUserText.label:'Remarks'
      remarks,
      @EndUserText.label:'Signature'
      signature,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      _nutrimain : redirected to parent ZC_NUTRITION_MAIN
}
