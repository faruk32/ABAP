@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view of ZEMR_INTL_TREAT'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZEMR_INTL_TREAT
  provider contract transactional_query as projection on ZHIMS_I_ZEMR_INTL_TREAT
{
    @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH

      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'AdmissionId',
      additionalBinding: [
                          { localElement: 'Patientid', element: 'customerid', usage: #FILTER_AND_RESULT },
                          { localElement: 'Zfname', element: 'zfname', usage: #FILTER_AND_RESULT },
                          { localElement: 'Zmname', element: 'zmname', usage: #FILTER_AND_RESULT },
                          { localElement: 'Zlname', element: 'zlname', usage: #FILTER_AND_RESULT },
                          { localElement: 'Age', element: 'zage', usage: #FILTER_AND_RESULT },
//                          { localElement: 'Ageunit', element: 'zage_unit', usage: #FILTER_AND_RESULT },
                          { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT }
                          ]}]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Episodeid,
    @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid', 
      additionalBinding: [{ localElement: 'Episodeid', element: 'AdmissionId', usage: #FILTER_AND_RESULT}]
        }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    key Patientid,
    Zfname,
    Zmname,
    Zlname,
    Age,
    Gender,
    Bedno,
    @Search.defaultSearchElement: true
    @Search.fuzzinessThreshold: 0.7
    @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_EXT_HOS_DOC', element:'DoctorName' } }]
    @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
    Condoc,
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
    Zcreatedby,
    Zcreatedat,
    Zchngdby,
    Zlcllastchanged,
    Zlastchanged
}
