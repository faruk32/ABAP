@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view for Normal Emr Int Treatment'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_EMR_NRL_INT_TREAT provider contract transactional_query 
as projection on ZHIMS_I_EMR_NRL_INT_TREAT
{
      @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7
    @Search.ranking: #HIGH

     @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId', 
      additionalBinding: [
                          { localElement: 'Patientid', element: 'customerid', usage: #FILTER_AND_RESULT },
                          { localElement: 'Patname', element: 'concatenated_name', usage: #FILTER_AND_RESULT },
                          { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
                          { localElement: 'Ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
                          { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT }]                     
     }]
     @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Episodeid,
    @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid'
//       additionalBinding: [
//                          { localElement: 'Episodeid', element: 'AdmissionId', usage: #FILTER_AND_RESULT},
       }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Patientid,
    Patname,
    Age,
    Ageunit,
    Gender,
    Bedno,
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7
    @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Consdoc,
    Zdate,
    Ztime,
    BedSorePrev,
    UlcerProphy,
    DvtProphy,
    InfecCont,
    BowelBladder,
    @UI.multiLineText: true
    ProvDiagnosis,
    @UI.multiLineText: true
    IntlInves,
    @UI.multiLineText: true
    NutritonPlan,
    @UI.multiLineText: true
    PlanCare,
    @UI.multiLineText: true
    RcntOpdInv,
    @Semantics.user.createdBy: true
    Zcreatedby,
    @Semantics.systemDateTime.createdAt: true
    Zcreatedat,
    @Semantics.user.lastChangedBy: true
    Zchngdby,
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    Zlcllastchanged,
    @Semantics.systemDateTime.lastChangedAt: true
    Zlastchanged
}
