@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for OPD Doctor Scheduling header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_OPD_DOC_SCH_HD
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_DOC_SCH_HD
{
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_SPECIALIZATIONTEXT', element: 'Type' } }]
      @Consumption.filter: {  multipleSelections: true, selectionType: #SINGLE}
  key Dept,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_specialization_doctor', element: 'DoctorName' },
         additionalBinding: [
         {localElement: 'Dept', element: 'Type', usage: #FILTER},
        {localElement: 'Docid', element: 'DoctorId', usage: #FILTER_AND_RESULT}] }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Docname,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
  key Location,
      Docid,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      /* Associations */
      _child : redirected to composition child ZHIMS_C_OPD_DOC_SCH_ITEM,
      _leave : redirected to composition child ZHIMS_C_OPD_DOC_LEAVE
}
