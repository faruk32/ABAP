@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Nutrition Table'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZC_NUTRI_TAB
  as projection on ZI_NUTRI_TAB
{
      @EndUserText.label:'Inp No.'
  key patient_code,
      @EndUserText.label:'Entry Date'
  key entry_date,
      @EndUserText.label:'Entry Time'
  key entry_time,
      @EndUserText.label:'Remarks'
      remarks,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      _nutrimain : redirected to parent ZC_NUTRITION_MAN
}
