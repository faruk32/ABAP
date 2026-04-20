@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for IPD CTVS type item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_DISCH_CTVSTY_ITEM as projection on ZHIMS_I_DISCH_CTVSTY_ITEM
{
    @UI.hidden: true
    key Paitentid,
    @UI.hidden: true
    key AdmId,
    @UI.hidden: true
    key DischargeId,
    @UI.hidden: true
    key Item,
    @Consumption.valueHelpDefinition: [{entity: { name: 'Zvh_doctors', element: 'DoctorName' },
       additionalBinding: [
       {localElement: 'Discipline', element: 'DoctorType', usage: #FILTER_AND_RESULT}] }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
    Doctor,    
//    @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_specialization_doctor', element: 'Type' },
//      additionalBinding: [
//      {localElement: 'Doctor', element: 'DoctorName', usage: #FILTER}
//      ], useForValidation: true }]
//      @Consumption.filter: {  multipleSelections: true, selectionType: #SINGLE}
    Discipline,
    Zlcllastchanged,
    Zlastchanged,
    _parent: redirected to parent ZHIMS_C_DISCH_CTVS 
}
