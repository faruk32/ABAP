@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C View for OPD Clinic Tele Booking'
//@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_OPD_CTB
  provider contract transactional_query
  as projection on ZHIMS_I_OPD_CTB


  //composition of target_data_source_name as _association_name
{
      //      @UI.hidden: true
      //      @ObjectModel.text.element: [  'Zfname','Zmname','Zlname' ]

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key Doctorid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
  key Zbookdate,
      @Consumption.valueHelpDefinition: [{ entity:{name : 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true}]
  key Location,
      @Consumption.valueHelpDefinition: [{entity: { name: 'zvh_specialization_doctor', element: 'DoctorName' },
            additionalBinding: [
         {localElement: 'spec', element: 'Description', usage: #FILTER}],
          useForValidation: true }]
      @Consumption.filter: {  multipleSelections: true, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      docname,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_SPECIALIZATIONTEXT', element: 'Description' },
      //      additionalBinding: [
      //      {localElement: 'docname', element: 'DoctorName', usage: #FILTER},
      //      {localElement: 'Doctorid', element: 'DoctorId', usage: #FILTER}
          useForValidation: true }]
      @Consumption.filter: {  multipleSelections: true, selectionType: #SINGLE}
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      spec,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      doctype,

      @Semantics.systemDateTime.lastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.createdAt:  true
      Zlastchanged,

      _child : redirected to composition child ZHIMS_C_OPD_CTB_SLOTS
      //    _association_name // Make association public
}
//where Availability = ''
