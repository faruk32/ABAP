@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Proj View ZHIMS_I_IPD_POSTBILL_SURG_ROLE'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_IPD_POSTBILL_SURG_ROLE
  as projection on ZHIMS_I_IPD_POSTBILL_SURG_ROLE
{
  key admid,
      @UI.hidden: true
  key patientid,
  key itemno,
      //      @UI.hidden: true
  key sydate,
      @Search.fuzzinessThreshold: 0.7
      @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      hosdoc,
      @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_ROLE_PLAY', entity.element: 'text' }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      rolepl,
      @Consumption.valueHelpDefinition: [{entity: { name: 'I_CURRENCY', element: 'Currency'}, useForValidation: true }]
      cuky_field,
      @Semantics.amount.currencyCode :'Cuky_Field'
      fees,
      cancel_rsn,
      remarks,
      cancel,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      _HDR  : redirected to parent ZHIMS_C_IPD_PROBILL_SURG_DTLS,
      _ROOT : redirected to ZHIMS_C_IPD_POBILL_HD_SURGERY
}
