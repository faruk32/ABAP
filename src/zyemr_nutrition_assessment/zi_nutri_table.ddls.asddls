@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface view for Nutrition Table'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZI_NUTRI_TABLE
  as select from znutrition_table
  association to parent ZI_NUTRITION_MAIN as _nutrimain on $projection.patient_code = _nutrimain.patient_code
{
  key patient_code,
  key entry_date,
  key entry_time,
      remarks,
      signature,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      
      _nutrimain
      
}
