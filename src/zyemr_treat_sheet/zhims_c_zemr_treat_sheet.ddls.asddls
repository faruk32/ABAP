@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZEMR_TREAT_SHEET'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_ZEMR_TREAT_SHEET
  provider contract transactional_query
  as projection on ZHIMS_I_ZEMR_TREAT_SHEET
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
                            { localElement: 'Gender', element: 'zgender', usage: #FILTER_AND_RESULT },
                            { localElement: 'Bedno', element: 'AllocBed', usage: #FILTER_AND_RESULT }]
       }]
      @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key Episodeid,
      @Consumption.valueHelpDefinition: [{entity.name: 'ZVH_EMR_PAITENT_ADM', entity.element: 'customerid',
        additionalBinding: [ { localElement: 'Episodeid', element: 'AdmissionId', usage: #FILTER_AND_RESULT}]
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
      @UI.multiLineText: true
      Pronote,
      //    BedSorePrev,
      //    UlcerProphy,
      //    DvtProphy,
      //    InfecCont,
      //    BowelBladder,
      //    ProvDiagnosis,
      //    IntlInves,
      //    NutritonPlan,
      //    PlanCare,
      //    RcntOpdInv,
      @Semantics.largeObject:{ mimeType: 'mimetype', fileName: 'filename',
                  contentDispositionPreference: #INLINE }
      attachment, // Pharmacy Bill Print
      @Semantics.mimeType: true
      mimetype,
      filename,
      Zcreatedby,
      Zcreatedat,
      Zchngdby,
      Zlcllastchanged,
      Zlastchanged,
      _INTIAL_TREAT : redirected to composition child ZHIMS_C_ZEMR_INTL_TREAT_READ
      //    _IntlTreat
}
